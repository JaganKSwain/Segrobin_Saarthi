import 'package:flutter/material.dart';
import '../models/bin_level.dart';
import '../services/firestore_service.dart';

class BinController extends ChangeNotifier {
  final FirestoreService _firestoreService;

  BinController(this._firestoreService);
  final String deviceId = 'device_001'; // Hardcoded for demo

  Stream<List<BinLevel>> get binLevelsStream =>
      _firestoreService.streamBinLevels(deviceId);
}
