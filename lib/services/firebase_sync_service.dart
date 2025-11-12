// import 'package:firebase_core/firebase_core.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../services/database_service.dart';
// // import '../models/session.dart';
// import '../models/location_point.dart';
//
// class FirebaseSyncService {
//   final DatabaseService _dbService = DatabaseService();
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   Future<bool> syncData() async {
//     try {
//       // Sync sessions first
//       final unsyncedSessions = await _dbService.getUnsyncedSessions();
//       for (final session in unsyncedSessions) {
//         await _firestore
//             .collection('sessions')
//             .doc(session.sessionId)
//             .set({
//           'start_time': session.startTime,
//           'end_time': session.endTime,
//           'created_at': FieldValue.serverTimestamp(),
//         });
//
//         await _dbService.markSessionAsSynced(session.id!);
//       }
//
//       // Sync locations
//       final unsyncedLocations = await _dbService.getUnsyncedLocations();
//       for (final location in unsyncedLocations) {
//         await _firestore
//             .collection('sessions')
//             .doc(location.sessionId)
//             .collection('locations')
//             .doc(location.id.toString())
//             .set({
//           'latitude': location.latitude,
//           'longitude': location.longitude,
//           'accuracy': location.accuracy,
//           'altitude': location.altitude,
//           'speed': location.speed,
//           'heading': location.heading,
//           'timestamp': location.timestamp,
//         });
//
//         await _dbService.markLocationAsSynced(location.id!);
//       }
//
//       return true;
//     } catch (e) {
//       print('Sync error: $e');
//       return false;
//     }
//   }
//
//   Future<bool> isOnline() async {
//     try {
//       await _firestore.collection('heartbeat').doc('check').get();
//       return true;
//     } catch (e) {
//       return false;
//     }
//   }
// }





import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import '../models/session.dart';
import '../models/location_point.dart';
import '../models/session_model.dart';
import '../models/tracking_session_model.dart';
import '../services/database_service.dart';

class FirebaseSyncService {
  static final FirebaseSyncService _instance = FirebaseSyncService._internal();
  factory FirebaseSyncService() => _instance;
  FirebaseSyncService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseService _dbService = DatabaseService();
  final Connectivity _connectivity = Connectivity();

  // Sync configuration
  static const int _maxBatchSize = 500; // Firestore batch limit
  static const String _lastSyncTimeKey = 'last_sync_time';
  static const String _syncEnabledKey = 'sync_enabled';

  bool _isSyncing = false;
  bool _syncEnabled = true;

  // Sync statistics
  int _lastSyncedSessions = 0;
  int _lastSyncedLocations = 0;
  DateTime? _lastSyncTime;

  bool get isSyncing => _isSyncing;
  bool get syncEnabled => _syncEnabled;
  int get lastSyncedSessions => _lastSyncedSessions;
  int get lastSyncedLocations => _lastSyncedLocations;
  DateTime? get lastSyncTime => _lastSyncTime;

  Future<void> initialize() async {
    await _loadSyncPreferences();
    _startAutoSync();
  }

  Future<void> _loadSyncPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _syncEnabled = prefs.getBool(_syncEnabledKey) ?? true;

      final lastSyncMillis = prefs.getInt(_lastSyncTimeKey);
      if (lastSyncMillis != null) {
        _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
      }
    } catch (e) {
      print('Error loading sync preferences: $e');
    }
  }

  Future<void> _saveSyncPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_syncEnabledKey, _syncEnabled);

      if (_lastSyncTime != null) {
        await prefs.setInt(_lastSyncTimeKey, _lastSyncTime!.millisecondsSinceEpoch);
      }
    } catch (e) {
      print('Error saving sync preferences: $e');
    }
  }

  Future<bool> isOnline() async {
    try {
      final connectivity = Connectivity();
      final connectivityResult = await connectivity.checkConnectivity();

      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }

      // Try to access Firestore with server source
      final firestore = FirebaseFirestore.instance;
      await firestore.collection('heartbeat')
          .limit(1)
          .get(const GetOptions(source: Source.server));

      return true;
    } catch (e) {
      print('Connectivity check error: $e');
      return false;
    }
    // try {
    //   final connectivityResult = await _connectivity.checkConnectivity();
    //   if (connectivityResult == ConnectivityResult.none) {
    //     return false;
    //   }
    //
    //   // Additional check by pinging Firebase
    //   await _firestore.collection('heartbeat').doc('connection_test').get(
    //     source: Source.serverAndCache,
    //   );
    //   return true;
    // } catch (e) {
    //   print('Connectivity check failed: $e');
    //   return false;
    // }
  }

  Future<SyncResult> syncData() async {
    if (_isSyncing) {
      return SyncResult(
        success: false,
        sessionsSynced: 0,
        locationsSynced: 0,
        error: 'Sync already in progress',
      );
    }

    if (!_syncEnabled) {
      return SyncResult(
        success: false,
        sessionsSynced: 0,
        locationsSynced: 0,
        error: 'Sync is disabled',
      );
    }

    if (!await isOnline()) {
      return SyncResult(
        success: false,
        sessionsSynced: 0,
        locationsSynced: 0,
        error: 'No internet connection',
      );
    }

    _isSyncing = true;
    int sessionsSynced = 0;
    int locationsSynced = 0;
    String? error;

    try {
      // Sync sessions first
      final sessionResult = await _syncSessions();
      sessionsSynced = sessionResult.sessionsSynced;

      if (sessionResult.error != null) {
        error = sessionResult.error;
      } else {
        // Sync locations for synced sessions
        final locationResult = await _syncLocations();
        locationsSynced = locationResult.locationsSynced;

        if (locationResult.error != null) {
          error = locationResult.error;
        }
      }

      // Update last sync time on success
      if (error == null) {
        _lastSyncTime = DateTime.now();
        _lastSyncedSessions = sessionsSynced;
        _lastSyncedLocations = locationsSynced;
        await _saveSyncPreferences();
      }

    } catch (e) {
      error = 'Sync failed: $e';
      print('Sync error: $e');
    } finally {
      _isSyncing = false;
    }

    return SyncResult(
      success: error == null,
      sessionsSynced: sessionsSynced,
      locationsSynced: locationsSynced,
      error: error,
    );
  }

  Future<SessionSyncResult> _syncSessions() async {
    final unsyncedSessions = await _dbService.getUnsyncedSessions();
    int sessionsSynced = 0;
    String? error;

    if (unsyncedSessions.isEmpty) {
      return SessionSyncResult(sessionsSynced: 0, error: null);
    }

    try {
      // Process sessions in batches if needed
      for (int i = 0; i < unsyncedSessions.length; i += _maxBatchSize) {
        final batch = _firestore.batch();
        final endIndex = i + _maxBatchSize < unsyncedSessions.length
            ? i + _maxBatchSize
            : unsyncedSessions.length;

        for (int j = i; j < endIndex; j++) {
          final session = unsyncedSessions[j];
          final sessionRef = _firestore
              .collection('sessions')
              .doc(session.sessionId);

          batch.set(sessionRef, {
            'session_id': session.sessionId,
            'start_time': session.startTime,
            'end_time': session.endTime,
            'device_info': await _getDeviceInfo(),
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          });

          // Mark as synced in local database
          await _dbService.markSessionAsSynced(session.id!);
          sessionsSynced++;
        }

        await batch.commit();

        // Small delay between batches to avoid rate limiting
        if (endIndex < unsyncedSessions.length) {
          await Future.delayed(Duration(milliseconds: 100));
        }
      }
    } catch (e) {
      error = 'Session sync failed: $e';
    }

    return SessionSyncResult(
      sessionsSynced: sessionsSynced,
      error: error,
    );
  }

  Future<LocationSyncResult> _syncLocations() async {
    final unsyncedLocations = await _dbService.getUnsyncedLocations();
    int locationsSynced = 0;
    String? error;

    if (unsyncedLocations.isEmpty) {
      return LocationSyncResult(locationsSynced: 0, error: null);
    }

    try {
      // Group locations by session for batch operations
      final locationsBySession = <String, List<LocationPoint>>{};
      for (final location in unsyncedLocations) {
        if (!locationsBySession.containsKey(location.sessionId)) {
          locationsBySession[location.sessionId] = [];
        }
        locationsBySession[location.sessionId]!.add(location as LocationPoint);
      }

      // Sync locations for each session
      for (final sessionId in locationsBySession.keys) {
        final sessionLocations = locationsBySession[sessionId]!;

        for (int i = 0; i < sessionLocations.length; i += _maxBatchSize) {
          final batch = _firestore.batch();
          final endIndex = i + _maxBatchSize < sessionLocations.length
              ? i + _maxBatchSize
              : sessionLocations.length;

          for (int j = i; j < endIndex; j++) {
            final location = sessionLocations[j];
            final locationRef = _firestore
                .collection('sessions')
                .doc(sessionId)
                .collection('locations')
                .doc('loc_${location.id}');

            batch.set(locationRef, {
              'latitude': location.latitude,
              'longitude': location.longitude,
              'accuracy': location.accuracy,
              'altitude': location.altitude,
              'speed': location.speed,
              'speed_accuracy': location.speedAccuracy,
              'heading': location.heading,
              'timestamp': location.timestamp,
              'session_id': sessionId,
              'created_at': FieldValue.serverTimestamp(),
            });

            // Mark as synced in local database
            await _dbService.markLocationAsSynced(location.id!);
            locationsSynced++;
          }

          await batch.commit();

          // Small delay between batches
          if (endIndex < sessionLocations.length) {
            await Future.delayed(Duration(milliseconds: 100));
          }
        }
      }
    } catch (e) {
      error = 'Location sync failed: $e';
    }

    return LocationSyncResult(
      locationsSynced: locationsSynced,
      error: error,
    );
  }

  Future<Map<String, dynamic>> _getDeviceInfo() async {
    // This would typically get device information
    return {
      'platform': 'flutter',
      'sync_timestamp': DateTime.now().toIso8601String(),
      'app_version': '1.0.0', // You can get this from package_info
    };
  }

  void _startAutoSync() {
    // Auto-sync every 5 minutes when online
    Future.delayed(Duration(minutes: 5), () async {
      if (_syncEnabled && await isOnline()) {
        await syncData();
      }
      _startAutoSync(); // Restart timer
    });
  }

  Future<void> setSyncEnabled(bool enabled) async {
    _syncEnabled = enabled;
    await _saveSyncPreferences();

    if (enabled && await isOnline()) {
      await syncData();
    }
  }


  Future<List<TrackingSession>> getCloudSessions() async {
    if (!await isOnline()) {
      throw Exception('No internet connection');
    }

    try {
      final querySnapshot = await _firestore
          .collection('sessions')
          .orderBy('created_at', descending: true)
          .limit(100)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return TrackingSession(
          sessionId: doc.id,
          startTime: (data['start_time'] as Timestamp).toDate(),
          endTime: data['end_time'] != null
              ? (data['end_time'] as Timestamp).toDate()
              : null,
          synced: true,
        );
      }).toList();
    } catch (e) {
      print('Error fetching cloud sessions: $e');
      throw e;
    }
  }

  Future<List<LocationPoint>> getCloudLocations(String sessionId) async {
    if (!await isOnline()) {
      throw Exception('No internet connection');
    }

    try {
      final querySnapshot = await _firestore
          .collection('sessions')
          .doc(sessionId)
          .collection('locations')
          .orderBy('timestamp', descending: false)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return LocationPoint(
          sessionId: sessionId,
          latitude: data['latitude'],
          longitude: data['longitude'],
          accuracy: data['accuracy'],
          altitude: data['altitude'],
          speed: data['speed'],
          speedAccuracy: data['speed_accuracy'],
          heading: data['heading'],
          timestamp: (data['timestamp'] as Timestamp).toDate(),
          synced: true,
        );
      }).toList();
    } catch (e) {
      print('Error fetching cloud locations: $e');
      throw e;
    }
  }

  Future<void> deleteCloudSession(String sessionId) async {
    if (!await isOnline()) {
      throw Exception('No internet connection');
    }

    try {
      // Delete all locations first
      final locationsSnapshot = await _firestore
          .collection('sessions')
          .doc(sessionId)
          .collection('locations')
          .get();

      final batch = _firestore.batch();
      for (final doc in locationsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete the session
      batch.delete(_firestore.collection('sessions').doc(sessionId));

      await batch.commit();
    } catch (e) {
      print('Error deleting cloud session: $e');
      throw e;
    }
  }

  Future<SyncStatistics> getSyncStatistics() async {
    final unsyncedSessions = await _dbService.getUnsyncedSessions();
    final unsyncedLocations = await _dbService.getUnsyncedLocations();

    return SyncStatistics(
      totalSessions: (await _dbService.getSessions()).length,
      unsyncedSessions: unsyncedSessions.length,
      unsyncedLocations: unsyncedLocations.length,
      lastSyncTime: _lastSyncTime,
      syncEnabled: _syncEnabled,
      isOnline: await isOnline(),
    );
  }

  // Real-time sync status listener
  Stream<SyncStatus> get syncStatusStream async* {
    yield SyncStatus(
      isSyncing: _isSyncing,
      lastSyncTime: _lastSyncTime,
      syncEnabled: _syncEnabled,
    );

    // Emit updates when sync state changes
    while (true) {
      await Future.delayed(Duration(seconds: 5));
      yield SyncStatus(
        isSyncing: _isSyncing,
        lastSyncTime: _lastSyncTime,
        syncEnabled: _syncEnabled,
      );
    }
  }
}

// Data classes for sync results
class SyncResult {
  final bool success;
  final int sessionsSynced;
  final int locationsSynced;
  final String? error;

  SyncResult({
    required this.success,
    required this.sessionsSynced,
    required this.locationsSynced,
    this.error,
  });
}

class SessionSyncResult {
  final int sessionsSynced;
  final String? error;

  SessionSyncResult({
    required this.sessionsSynced,
    this.error,
  });
}

class LocationSyncResult {
  final int locationsSynced;
  final String? error;

  LocationSyncResult({
    required this.locationsSynced,
    this.error,
  });
}

class SyncStatistics {
  final int totalSessions;
  final int unsyncedSessions;
  final int unsyncedLocations;
  final DateTime? lastSyncTime;
  final bool syncEnabled;
  final bool isOnline;

  SyncStatistics({
    required this.totalSessions,
    required this.unsyncedSessions,
    required this.unsyncedLocations,
    required this.lastSyncTime,
    required this.syncEnabled,
    required this.isOnline,
  });
}

class SyncStatus {
  final bool isSyncing;
  final DateTime? lastSyncTime;
  final bool syncEnabled;

  SyncStatus({
    required this.isSyncing,
    required this.lastSyncTime,
    required this.syncEnabled,
  });
}