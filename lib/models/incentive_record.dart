import 'package:cloud_firestore/cloud_firestore.dart';

class IncentiveRecord {
  final String id;
  final double weightKg;
  final double amount;
  final DateTime timestamp;

  IncentiveRecord({
    required this.id,
    required this.weightKg,
    required this.amount,
    required this.timestamp,
  });

  factory IncentiveRecord.fromMap(String id, Map<String, dynamic> map) {
    return IncentiveRecord(
      id: id,
      weightKg: map['weightKg']?.toDouble() ?? 0.0,
      amount: map['amount']?.toDouble() ?? 0.0,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'amount': amount,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
