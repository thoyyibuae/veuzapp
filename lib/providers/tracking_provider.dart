import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:veuzapp/services/connectivity_service.dart';
import '../constants/widget_toast.dart';
import '../models/session_model.dart';
import '../models/location_model.dart';
import '../models/tracking_session_model.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';
import 'package:fluttertoast/fluttertoast.dart' as FlutterToasts;
import 'package:fluttertoast/fluttertoast.dart';


class TrackingProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();
  final LocationService _locationService = LocationService();
  final Uuid _uuid = const Uuid();

  TrackingSession? _currentSession;
  List<TrackingSession> _sessions = [];
  List<LocationData> _currentLocations = [];
  bool _isTracking = false;
  bool _isOnline = true;
  ConnectivityService _connectivityService = ConnectivityService();
  TrackingSession? get currentSession => _currentSession;
  List<TrackingSession> get sessions => _sessions;
  List<LocationData> get currentLocations => _currentLocations;
  bool get isTracking => _isTracking;
  bool get isOnline => _isOnline;


  TrackingProvider()
  {

    _initialize();
  }

  Future<void> _initialize() async {
    await _loadSessions();
    await checkConnectivity();
    await _locationService.initializeLocationService();

    // Listen to connectivity changes
    _connectivityService.connectivityStream.listen((online) {
      print('🔌 Connectivity changed: $online');
      _isOnline = online;
      notifyListeners();
    });
  }

  Future<void> _loadSessions() async {
    _sessions = await _databaseService.getSessions();
    notifyListeners();
  }


  Future<dynamic> checkConnectivity() async {
    // Implement connectivity check
    _isOnline = await _connectivityService.isOnline();


    // _isOnline = _isOnline ? true :false; // Placeholder
    notifyListeners();
  }

  Future<void> startTracking() async {
    if (_isTracking) return;

    final sessionId = _uuid.v4();
    final newSession = TrackingSession(
      sessionId: sessionId,
      startTime: DateTime.now(),
    );

    await _databaseService.insertSession(newSession);

    _currentSession = newSession;
    _isTracking = true;
    _currentLocations = [];

    // Start listening to location updates
    _startLocationUpdates();

    notifyListeners();
  }

  void _startLocationUpdates() {
    _locationService.getLocationStream().listen(( locationData) {
      LocationData  location = LocationData(
        sessionId:

        _currentSession!.sessionId??"",
        latitude: locationData.latitude!,
        longitude: locationData.longitude!,
        accuracy: locationData.accuracy,
        altitude: locationData.altitude,
        speed: locationData.speed,
        speedAccuracy: locationData.speedAccuracy,
        heading: locationData.heading,
        timestamp: DateTime.now(),
      );
      print("The given location is :${locationData.speed}");
      if (_isTracking && _currentSession != null) {
        _addLocationPoint(location);
      }
    });
  }

  Future<void> _addLocationPoint(LocationData ? locationData) async {
    final location = LocationData(
      sessionId: _currentSession!.sessionId,
      latitude: locationData!.latitude,
      longitude: locationData.longitude,
      accuracy: locationData.accuracy,
      altitude: locationData.altitude,
      speed: locationData.speed,
      speedAccuracy: locationData.speedAccuracy,
      heading: locationData.heading,
      timestamp: DateTime.now(),
    );

    await _databaseService.insertLocation(location);
    _currentLocations.add(location);

    // Sync to Firebase if online
    if (_isOnline) {
      await _syncDataToFirebase();
    }

    notifyListeners();
  }

  Future<void> stopTracking() async {
    if (!_isTracking || _currentSession == null) return;

    final updatedSession = TrackingSession(
      id: _currentSession!.id,
      sessionId: _currentSession!.sessionId,
      startTime: _currentSession!.startTime,
      endTime: DateTime.now(),
      synced: _currentSession!.synced,
    );
print("The stopped data :${updatedSession.toMap()}");
    await _databaseService.updateSession(updatedSession);

    _isTracking = false;
    _currentSession = null;

    if (_isOnline) {
      await _syncDataToFirebase();
    }

    await _loadSessions();
    notifyListeners();
  }

  Future<void> _syncDataToFirebase() async {
    try {
      // Sync unsynced sessions
      final unsyncedSessions = await _databaseService.getUnsyncedSessions();
      for (final session in unsyncedSessions) {
        await _firebaseService.syncSessionToFirestore(session);
        await _databaseService.markSessionAsSynced(session.id!);
      }

      // Sync unsynced locations
      final unsyncedLocations = await _databaseService.getUnsyncedLocations();
      for (final location in unsyncedLocations) {
        await _firebaseService.syncLocationToFirestore(location);
        await _databaseService.markLocationAsSynced(location.id!);
      }
      ToastMessage.successToast("Synced Success");
    } catch (e) {

      ToastMessage.successToast("Syncing Failed : $e");
      print('Sync error: $e');
    }
  }

  Future<void> loadSessionLocations(String sessionId) async {
    _currentLocations = await _databaseService.getLocationsForSession(sessionId);
    notifyListeners();
  }

  Future<void> manualSync() async {
    await _syncDataToFirebase();
    await _loadSessions();
    notifyListeners();
  }
}