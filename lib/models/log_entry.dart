import 'package:cloud_firestore/cloud_firestore.dart';

class LogEntry {
  final String id;
  final String binId;
  final String eventType; // full, empty
  final int level;
  final double? weight;
  final DateTime timestamp;

  LogEntry({
    required this.id,
    required this.binId,
    required this.eventType,
    required this.level,
    this.weight,
    required this.timestamp,
  });

  factory LogEntry.fromMap(String id, Map<String, dynamic> map) {
    return LogEntry(
      id: id,
      binId: map['binId'] ?? '',
      eventType: map['eventType'] ?? '',
      level: map['level']?.toInt() ?? 0,
      weight: map['weight']?.toDouble(),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'binId': binId,
      'eventType': eventType,
      'level': level,
      'weight': weight,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
