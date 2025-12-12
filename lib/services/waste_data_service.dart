import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../utils/odisha_data.dart';

class WasteDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'waste_metrics';

  // Generate a standardized document ID
  // e.g., state_Odisha, dist_Khurda, blk_Khurda_Bhubaneswar_Block_1
  String _getDocId(String locationType, String locationName, [String? districtName]) {
    locationName = locationName.replaceAll(' ', '_');
    if (locationType == 'State') {
      return 'state_$locationName';
    } else if (locationType == 'District') {
      return 'dist_$locationName';
    } else {
      // For Block, we ideally need the District name to ensure uniqueness
      // If direct mapping isn't available, we'll just use the block name + prefix
      // In a real app, strict hierarchy is better.
      if (districtName != null) {
          districtName = districtName.replaceAll(' ', '_');
           return 'blk_${districtName}_$locationName';
      }
      return 'blk_$locationName';
    }
  }

  // Get realtime stream for a specific location
  Stream<WasteMetrics> getMetricsStream(String locationType, String locationName, [String? districtName]) {
    final docId = _getDocId(locationType, locationName, districtName);
    
    return _firestore.collection(_collection).doc(docId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return WasteMetrics.fromMap(doc.data()!);
      } else {
        return WasteMetrics.zero();
      }
    });
  }

  // Update metrics (used by simulator)
  Future<void> updateMetrics(String locationType, String locationName, WasteMetrics metrics, [String? districtName]) async {
     final docId = _getDocId(locationType, locationName, districtName);
     try {
       await _firestore.collection(_collection).doc(docId).set(metrics.toMap());
     } catch(e) {
       debugPrint('Error updating metrics for $docId: $e');
     }
  }
}
