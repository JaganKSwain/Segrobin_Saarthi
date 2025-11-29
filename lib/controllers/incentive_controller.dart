import 'package:flutter/material.dart';
import '../models/incentive_record.dart';
import '../services/firestore_service.dart';

class IncentiveController extends ChangeNotifier {
  final FirestoreService _firestoreService;

  IncentiveController(this._firestoreService);
  final String deviceId = 'device_001';
  final String userId = 'user_001'; // Hardcoded for demo

  Stream<double> get currentWeightStream =>
      _firestoreService.streamCurrentRecyclableWeight(deviceId);

  Stream<List<IncentiveRecord>> get incentivesStream =>
      _firestoreService.streamIncentives(deviceId);

  Stream<Map<String, dynamic>> get userSummaryStream =>
      _firestoreService.streamUserSummary(userId);
}
