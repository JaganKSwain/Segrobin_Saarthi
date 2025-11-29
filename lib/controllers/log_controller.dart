import 'package:flutter/material.dart';
import '../models/log_entry.dart';
import '../services/firestore_service.dart';

class LogController extends ChangeNotifier {
  final FirestoreService _firestoreService;

  LogController(this._firestoreService);
  final String deviceId = 'device_001';

  Stream<List<LogEntry>> get logsStream =>
      _firestoreService.streamLogs(deviceId);
}
