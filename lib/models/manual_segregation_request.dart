class ManualSegregationRequest {
  final String requestId;
  final String? imageUrl; // URL to the image of the waste
  final DateTime timestamp;

  ManualSegregationRequest({
    required this.requestId,
    this.imageUrl,
    required this.timestamp,
  });

  factory ManualSegregationRequest.fromMap(Map<String, dynamic> map) {
    return ManualSegregationRequest(
      requestId: map['requestId'] ?? '',
      imageUrl: map['imageUrl'],
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
