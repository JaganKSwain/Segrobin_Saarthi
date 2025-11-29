import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bin_level.dart';
import '../models/log_entry.dart';
import '../models/incentive_record.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Bins ---
  Stream<List<BinLevel>> streamBinLevels(String deviceId) {
    return _db
        .collection('devices')
        .doc(deviceId)
        .collection('bins')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => BinLevel.fromMap(doc.data())).toList();
    });
  }

  Future<void> updateBinLevel(String deviceId, BinLevel binLevel) async {
    await _db
        .collection('devices')
        .doc(deviceId)
        .collection('bins')
        .doc(binLevel.binId)
        .set(binLevel.toMap());
  }

  // --- Logs ---
  Stream<List<LogEntry>> streamLogs(String deviceId) {
    return _db
        .collection('devices')
        .doc(deviceId)
        .collection('logs')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LogEntry.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> addLogEntry(String deviceId, LogEntry log) async {
    await _db
        .collection('devices')
        .doc(deviceId)
        .collection('logs')
        .add(log.toMap());
  }

  // --- Incentives ---
  Stream<double> streamCurrentRecyclableWeight(String deviceId) {
    return _db
        .collection('devices')
        .doc(deviceId)
        .collection('recyclableWeight')
        .doc('current')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return (doc.data()!['weightKg'] as num?)?.toDouble() ?? 0.0;
      }
      return 0.0;
    });
  }

  Future<void> updateCurrentRecyclableWeight(String deviceId, double weight) async {
    await _db
        .collection('devices')
        .doc(deviceId)
        .collection('recyclableWeight')
        .doc('current')
        .set({
      'weightKg': weight,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<IncentiveRecord>> streamIncentives(String deviceId) {
    return _db
        .collection('devices')
        .doc(deviceId)
        .collection('incentives')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => IncentiveRecord.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Stream<Map<String, dynamic>> streamUserSummary(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('summary')
        .doc('incentives')
        .snapshots()
        .map((doc) {
      return doc.data() ?? {};
    });
  }
}
