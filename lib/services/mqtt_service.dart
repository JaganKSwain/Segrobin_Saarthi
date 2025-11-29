import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'firestore_service.dart';
import '../models/bin_level.dart';
import '../models/manual_segregation_request.dart';

class MqttService {
  final FirestoreService _firestoreService;
  late MqttServerClient client;

  // Hardcoded for demo, ideally configurable
  final String broker = 'broker.hivemq.com';
  final int port = 1883;
  final String deviceId = 'device_001'; // Example Device ID
  final String clientId = 'segrobin_app_client';

  // Callback for manual segregation requests
  Function(ManualSegregationRequest)? onManualSegregationRequest;

  MqttService(this._firestoreService);

  Future<void> connect() async {
    client = MqttServerClient(broker, clientId);
    client.logging(on: false);
    client.keepAlivePeriod = 20;
    client.onDisconnected = _onDisconnected;
    client.onConnected = _onConnected;
    client.onSubscribed = _onSubscribed;

    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .withWillTopic('willtopic')
        .withWillMessage('My Will message')
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);
    client.connectionMessage = connMess;

    try {
      if (kDebugMode) {
        print('MQTT: Connecting to $broker...');
      }
      await client.connect();
    } on NoConnectionException catch (e) {
      if (kDebugMode) {
        print('MQTT: Client exception - $e');
      }
      client.disconnect();
    } on SocketException catch (e) {
      if (kDebugMode) {
        print('MQTT: Socket exception - $e');
      }
      client.disconnect();
    }

    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      if (kDebugMode) {
        print('MQTT: Connected');
      }
      _subscribeToTopics();
      _listenToMessages();
    } else {
      if (kDebugMode) {
        print(
            'MQTT: Connection failed - disconnecting, status is ${client.connectionStatus}');
      }
      client.disconnect();
    }
  }

  void _subscribeToTopics() {
    final fillLevelTopic = 'segrobin/$deviceId/fill_levels';
    final weightTopic = 'segrobin/$deviceId/weight';
    final manualSegregationTopic = 'segrobin/$deviceId/manual_segregation';

    client.subscribe(fillLevelTopic, MqttQos.atMostOnce);
    client.subscribe(weightTopic, MqttQos.atMostOnce);
    client.subscribe(manualSegregationTopic, MqttQos.atMostOnce);
  }

  void _listenToMessages() {
    client.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      final recMess = c![0].payload as MqttPublishMessage;
      final pt =
          MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
      final topic = c[0].topic;

      if (kDebugMode) {
        print('MQTT: Received message on $topic: $pt');
      }

      _handleMessage(topic, pt);
    });
  }

  void _handleMessage(String topic, String payload) {
    try {
      final data = jsonDecode(payload);

      if (topic.endsWith('/fill_levels')) {
        _updateBinLevels(data);
      } else if (topic.endsWith('/weight')) {
        _updateWeight(data);
      } else if (topic.endsWith('/manual_segregation')) {
        _handleManualSegregation(data);
      }
    } catch (e) {
      if (kDebugMode) {
        print('MQTT: Error parsing message - $e');
      }
    }
  }

  void _updateBinLevels(Map<String, dynamic> data) {
    // Expected: { "organic": 65, "recyclable": 40, "hazardous": 85, "timestamp": "..." }
    final timestamp = DateTime.now(); // Use current time or parse from payload

    final bins = ['organic', 'recyclable', 'hazardous'];
    for (var binId in bins) {
      if (data.containsKey(binId)) {
        final level = data[binId] as int;
        String status = 'normal';
        if (level > 90) {
          status = 'full';
        } else if (level > 75) {
          status = 'warning';
        }

        final binLevel = BinLevel(
          binId: binId,
          level: level,
          status: status,
          lastUpdated: timestamp,
        );
        _firestoreService.updateBinLevel(deviceId, binLevel);
      }
    }
  }

  void _updateWeight(Map<String, dynamic> data) {
    // Expected: { "recyclable_weight": 2.35, "timestamp": "..." }
    if (data.containsKey('recyclable_weight')) {
      final weight = (data['recyclable_weight'] as num).toDouble();
      _firestoreService.updateCurrentRecyclableWeight(deviceId, weight);
    }
  }

  void _handleManualSegregation(Map<String, dynamic> data) {
    // Expected: { "requestId": "...", "imageUrl": "...", "timestamp": "..." }
    final request = ManualSegregationRequest.fromMap(data);
    if (onManualSegregationRequest != null) {
      onManualSegregationRequest!(request);
    }
  }

  void publishManualDecision(String decision) {
    final topic = 'segrobin/$deviceId/manual_decision';
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode({'decision': decision}));
    client.publishMessage(topic, MqttQos.exactlyOnce, builder.payload!);
  }

  void _onConnected() {
    if (kDebugMode) {
      print('MQTT: Connected');
    }
  }

  void _onDisconnected() {
    if (kDebugMode) {
      print('MQTT: Disconnected');
    }
  }

  void _onSubscribed(String topic) {
    if (kDebugMode) {
      print('MQTT: Subscribed to $topic');
    }
  }
}
