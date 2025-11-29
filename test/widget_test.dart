// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:segrobin_saarthi/main.dart';
import 'package:segrobin_saarthi/services/firestore_service.dart';
import 'package:segrobin_saarthi/services/mqtt_service.dart';
import 'package:segrobin_saarthi/models/bin_level.dart';
import 'package:segrobin_saarthi/models/log_entry.dart';
import 'package:segrobin_saarthi/models/incentive_record.dart';

class FakeFirestoreService implements FirestoreService {
  @override
  Stream<List<BinLevel>> streamBinLevels(String deviceId) => Stream.value([]);

  @override
  Future<void> updateBinLevel(String deviceId, BinLevel binLevel) async {}

  @override
  Stream<List<LogEntry>> streamLogs(String deviceId) => Stream.value([]);

  @override
  Future<void> addLogEntry(String deviceId, LogEntry log) async {}

  @override
  Stream<double> streamCurrentRecyclableWeight(String deviceId) =>
      Stream.value(0.0);

  @override
  Future<void> updateCurrentRecyclableWeight(
      String deviceId, double weight) async {}

  @override
  Stream<List<IncentiveRecord>> streamIncentives(String deviceId) =>
      Stream.value([]);

  @override
  Stream<Map<String, dynamic>> streamUserSummary(String userId) =>
      Stream.value({});
}

class FakeMqttService extends MqttService {
  FakeMqttService() : super(FakeFirestoreService());

  @override
  Future<void> connect() async {}
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(SegroBinApp(
      firestoreService: FakeFirestoreService(),
      mqttService: FakeMqttService(),
    ));

    // Verify that the app builds and shows the main navigation
    expect(find.byType(MainNavigation), findsOneWidget);
    expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
  });
}
