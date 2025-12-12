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

  // HiveMQ Cloud configuration
  final String broker =
      'f7560ba925b44aefa8ab6e85a541709b.s1.eu.hivemq.cloud'; // e.g. cluster-id.s1.eu.hivemq.cloud
  final int port = 8883;
  final String username = 'segrobin';
  final String password = 'Poiuy@2005trewq';

  final String deviceId = 'segrobin'; // User specified client/device ID
  final String clientId =
      'segrobin_app_client_${DateTime.now().millisecondsSinceEpoch}'; // Unique ID for the app

  // Callback for manual segregation requests
  Function(ManualSegregationRequest)? onManualSegregationRequest;

  MqttService(this._firestoreService);

  Future<void> connect() async {
    client = MqttServerClient.withPort(broker, clientId, port);
    client.logging(on: true);
    client.keepAlivePeriod = 20;
    client.onDisconnected = _onDisconnected;
    client.onConnected = _onConnected;
    client.onSubscribed = _onSubscribed;

    // HiveMQ Cloud requires a secure connection
    client.secure = true;
    client.securityContext = SecurityContext.defaultContext;

    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(username, password) // Authentication required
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
    } catch (e) {
      if (kDebugMode) {
        print('MQTT: Generic exception - $e');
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
    // User specified topics: segrobin/fill_level, segrobin/status
    // Assuming hierarchy: segrobin/fill_level, segrobin/status
    // Also keeping weight and manual segregation for full functionality

    const fillLevelTopic = 'segrobin/fill_level';
    const statusTopic = 'segrobin/status'; // Maybe this contains weight?
    const weightTopic = 'segrobin/weight'; // Adding just in case
    const manualSegregationTopic = 'segrobin/manual_segregation';

    client.subscribe(fillLevelTopic, MqttQos.atMostOnce);
    client.subscribe(statusTopic, MqttQos.atMostOnce);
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

      if (topic.endsWith('/fill_level')) {
        _updateBinLevels(data);
      } else if (topic.endsWith('/status')) {
        // Assuming status might contain weight or other info
        // If status is just "online", we ignore.
        // If it has weight:
        if (data.containsKey('recyclable_weight')) {
          _updateWeight(data);
        }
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
    final timestamp = DateTime.now();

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
    const topic = 'segrobin/manual_decision';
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
