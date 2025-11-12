class Session {
  int? id;
  String sessionId;
  DateTime startTime;
  DateTime? endTime;
  bool synced;

  Session({
    this.id,
    required this.sessionId,
    required this.startTime,
    this.endTime,
    this.synced = false,
  });

  Map<String, dynamic> toMap(bool ? isStart) {
    return {
      'id': id,
      'session_id': sessionId,
      'start_time': startTime.toIso8601String(),
      'end_time': isStart! ? null:DateTime.now().toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'],
      sessionId: map['session_id'],
      startTime: DateTime.parse(map['start_time']),
      endTime: map['end_time'] != null ? DateTime.parse(map['end_time']) : null,
      synced: map['synced'] == 1,
    );
  }
}