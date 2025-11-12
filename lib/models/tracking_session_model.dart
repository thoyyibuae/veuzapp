class TrackingSession {
  final int? id;
  final String sessionId;
  final DateTime startTime;
  final DateTime? endTime;
  final bool synced;


  TrackingSession({
    this.id,
    required this.sessionId,
    required this.startTime,
    this.endTime,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'start_time': startTime.toIso8601String(),
      'end_time': DateTime.now().toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory TrackingSession.fromMap(Map<String, dynamic> map) {
    return TrackingSession(
      id: map['id'],
      sessionId: map['session_id'],
      startTime: DateTime.parse(map['start_time']),
      endTime: map['end_time'] != null ? DateTime.parse(map['end_time']) : null,
      synced: map['synced'] == 1,
    );
  }
}