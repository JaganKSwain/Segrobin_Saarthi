import 'package:cloud_firestore/cloud_firestore.dart';

class BinLevel {
  final String binId; // organic, recyclable, hazardous
  final int level; // 0-100
  final String status; // normal, warning, full
  final DateTime lastUpdated;

  BinLevel({
    required this.binId,
    required this.level,
    required this.status,
    required this.lastUpdated,
  });

  factory BinLevel.fromMap(Map<String, dynamic> map) {
    return BinLevel(
      binId: map['binId'] ?? '',
      level: map['level']?.toInt() ?? 0,
      status: map['status'] ?? 'normal',
      lastUpdated: (map['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'binId': binId,
      'level': level,
      'status': status,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}
