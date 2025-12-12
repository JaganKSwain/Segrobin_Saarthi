import 'dart:math';

class OdishaData {
  static const List<String> districts = [
    'Angul',
    'Balangir',
    'Balasore',
    'Bargarh',
    'Bhadrak',
    'Boudh',
    'Cuttack',
    'Deogarh',
    'Dhenkanal',
    'Gajapati',
    'Ganjam',
    'Jagatsinghpur',
    'Jajpur',
    'Jharsuguda',
    'Kalahandi',
    'Kandhamal',
    'Kendrapara',
    'Kendujhar',
    'Khordha',
    'Koraput',
    'Malkangiri',
    'Mayurbhanj',
    'Nabarangpur',
    'Nayagarh',
    'Nuapada',
    'Puri',
    'Rayagada',
    'Sambalpur',
    'Subarnapur',
    'Sundargarh',
  ];

  // Dummy map to simulate blocks/municipalities for each district
  // Key: District Name, Value: List of Block/Municipality names
  static List<String> getBlocksForDistrict(String district) {
    // Generate some consistent dummy data for demo purposes
    return List.generate(
      5,
      (index) => '$district Block ${index + 1}',
    )..add('$district Municipality');
  }

  // Dummy Waste Metrics Generator
  static WasteMetrics getMetricsForLocation(String locationType, String name) {
    final random = Random(name.hashCode); // Consistent random based on name
    return WasteMetrics(
      dailyWasteTonnes: (random.nextDouble() * 100).roundToDouble(),
      segregatedPercentage: 40 + random.nextDouble() * 40, // 40-80%
      householdCompliance: 50 + random.nextDouble() * 40, // 50-90%
      wetWasteTonnes: (random.nextDouble() * 50).roundToDouble(),
      dryWasteTonnes: (random.nextDouble() * 30).roundToDouble(),
      hazardousWasteTonnes: (random.nextDouble() * 10).roundToDouble(),
      monthlyTrend: List.generate(6, (_) => (random.nextDouble() * 100).roundToDouble()),
    );
  }
}

class WasteMetrics {
  final double dailyWasteTonnes;
  final double segregatedPercentage;
  final double householdCompliance;
  final double wetWasteTonnes;
  final double dryWasteTonnes;
  final double hazardousWasteTonnes;
  final List<double> monthlyTrend;

  WasteMetrics({
    required this.dailyWasteTonnes,
    required this.segregatedPercentage,
    required this.householdCompliance,
    required this.wetWasteTonnes,
    required this.dryWasteTonnes,
    required this.hazardousWasteTonnes,
    required this.monthlyTrend,
  });

  Map<String, dynamic> toMap() {
    return {
      'dailyWasteTonnes': dailyWasteTonnes,
      'segregatedPercentage': segregatedPercentage,
      'householdCompliance': householdCompliance,
      'wetWasteTonnes': wetWasteTonnes,
      'dryWasteTonnes': dryWasteTonnes,
      'hazardousWasteTonnes': hazardousWasteTonnes,
      'monthlyTrend': monthlyTrend,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }

  factory WasteMetrics.fromMap(Map<String, dynamic> map) {
    return WasteMetrics(
      dailyWasteTonnes: (map['dailyWasteTonnes'] ?? 0).toDouble(),
      segregatedPercentage: (map['segregatedPercentage'] ?? 0).toDouble(),
      householdCompliance: (map['householdCompliance'] ?? 0).toDouble(),
      wetWasteTonnes: (map['wetWasteTonnes'] ?? 0).toDouble(),
      dryWasteTonnes: (map['dryWasteTonnes'] ?? 0).toDouble(),
      hazardousWasteTonnes: (map['hazardousWasteTonnes'] ?? 0).toDouble(),
      monthlyTrend: List<double>.from(
          (map['monthlyTrend'] ?? []).map((e) => e.toDouble())),
    );
  }
  
  // Empty/Zero state
  static WasteMetrics zero() {
    return WasteMetrics(
        dailyWasteTonnes: 0,
        segregatedPercentage: 0,
        householdCompliance: 0,
        wetWasteTonnes: 0,
        dryWasteTonnes: 0,
        hazardousWasteTonnes: 0,
        monthlyTrend: [0, 0, 0, 0, 0, 0],
    );
  }
}
