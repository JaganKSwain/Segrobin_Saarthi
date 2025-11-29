import 'package:flutter/material.dart';
import '../models/manual_segregation_request.dart';
import '../services/mqtt_service.dart';

class ManualSegregationController extends ChangeNotifier {
  ManualSegregationRequest? _currentRequest;
  ManualSegregationRequest? get currentRequest => _currentRequest;

  void setRequest(ManualSegregationRequest request) {
    _currentRequest = request;
    notifyListeners();
  }

  void clearRequest() {
    _currentRequest = null;
    notifyListeners();
  }

  void submitDecision(MqttService mqttService, String decision) {
    mqttService.publishManualDecision(decision);
    clearRequest();
  }
}
