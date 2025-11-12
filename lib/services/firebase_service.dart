import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/session_model.dart';
import '../models/location_model.dart';
import '../models/tracking_session_model.dart';

class FirebaseService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> syncSessionToFirestore(TrackingSession session) async {
    try {
      await _firestore
          .collection('sessions')
          .doc(session.sessionId)
          .set({
        'session_id': session.sessionId,
        'start_time': session.startTime,
        'end_time': session.endTime,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to sync session: $e');
    }
  }

  Future<void> syncLocationToFirestore(LocationData location) async {
    try {
      await _firestore
          .collection('sessions')
          .doc(location.sessionId)
          .collection('locations')
          .doc(location.id.toString())
          .set({
        'latitude': location.latitude,
        'longitude': location.longitude,
        'accuracy': location.accuracy,
        'altitude': location.altitude,
        'speed': location.speed,
        'speed_accuracy': location.speedAccuracy,
        'heading': location.heading,
        'timestamp': location.timestamp,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to sync location: $e');
    }
  }

  Future<List<TrackingSession>> getSessionsFromFirestore() async {
    try {
      final querySnapshot = await _firestore
          .collection('sessions')
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return TrackingSession(
          sessionId: data['session_id'],
          startTime: (data['start_time'] as Timestamp).toDate(),
          endTime: data['end_time'] != null
              ? (data['end_time'] as Timestamp).toDate()
              : null,
          synced: true,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch sessions: $e');
    }
  }
}