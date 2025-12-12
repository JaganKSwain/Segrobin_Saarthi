import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/waste_data_service.dart';
import '../../utils/odisha_data.dart';

class AdminSimulatorScreen extends StatefulWidget {
  const AdminSimulatorScreen({super.key});

  @override
  State<AdminSimulatorScreen> createState() => _AdminSimulatorScreenState();
}

class _AdminSimulatorScreenState extends State<AdminSimulatorScreen> {
  bool _isSimulating = false;
  final Random _random = Random();
  String _log = 'Simulator ready...';

  void _addLog(String message) {
    if (mounted) {
      setState(() {
        _log = '$message\n$_log';
      });
    }
  }

  // Update a random block in a random district
  Future<void> _simulateRandomUpdate() async {
    final dataService = context.read<WasteDataService>();
    final district = OdishaData.districts[_random.nextInt(OdishaData.districts.length)];
    final blocks = OdishaData.getBlocksForDistrict(district);
    final block = blocks[_random.nextInt(blocks.length)];

    // Generate random fluctuating data
    // Base values + noise
    final metrics = WasteMetrics(
      dailyWasteTonnes: 50 + _random.nextDouble() * 20,
      segregatedPercentage: 60 + _random.nextDouble() * 20,
      householdCompliance: 70 + _random.nextDouble() * 15,
      wetWasteTonnes: 30 + _random.nextDouble() * 10,
      dryWasteTonnes: 15 + _random.nextDouble() * 5,
      hazardousWasteTonnes: 5 + _random.nextDouble() * 2,
      // Create a shifting trend
      monthlyTrend: List.generate(6, (_) => 50 + _random.nextDouble() * 50),
    );

    await dataService.updateMetrics('Block', block, metrics, district);
    _addLog('Updated: $block ($district)');

    // Also update district aggregation (simplified sum for demo)
    // In a real cloud function, this would trigger automatically.
    // Here we'll just push a "District" update based on this block's impact
    // For demo purposes, we'll just randomize the district stats slightly to show movement
     final distMetrics = WasteMetrics(
      dailyWasteTonnes: 500 + _random.nextDouble() * 50,
      segregatedPercentage: 65 + _random.nextDouble() * 10,
      householdCompliance: 75 + _random.nextDouble() * 10,
      wetWasteTonnes: 300 + _random.nextDouble() * 30,
      dryWasteTonnes: 150 + _random.nextDouble() * 20,
      hazardousWasteTonnes: 50 + _random.nextDouble() * 10,
      monthlyTrend: List.generate(6, (_) => 500 + _random.nextDouble() * 100),
    );
    await dataService.updateMetrics('District', district, distMetrics);

    // And State
     final stateMetrics = WasteMetrics(
      dailyWasteTonnes: 15000 + _random.nextDouble() * 500,
      segregatedPercentage: 70 + _random.nextDouble() * 5,
      householdCompliance: 80 + _random.nextDouble() * 5,
      wetWasteTonnes: 9000 + _random.nextDouble() * 300,
      dryWasteTonnes: 4500 + _random.nextDouble() * 200,
      hazardousWasteTonnes: 1500 + _random.nextDouble() * 100,
      monthlyTrend: List.generate(6, (_) => 15000 + _random.nextDouble() * 1000),
    );
     await dataService.updateMetrics('State', 'Odisha', stateMetrics);
  }

  void _toggleLiveSimulation() async {
    if (_isSimulating) {
      setState(() => _isSimulating = false);
      _addLog('Simulation stopped.');
      return;
    }

    setState(() => _isSimulating = true);
    _addLog('Starting live simulation...');
    
    while (_isSimulating && mounted) {
      await _simulateRandomUpdate();
      await Future.delayed(const Duration(milliseconds: 1500)); // Update every 1.5s
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Data Simulator', style: GoogleFonts.outfit()),
        backgroundColor: Colors.blueGrey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.cloud_sync, size: 64, color: Colors.blueGrey),
            const SizedBox(height: 16),
            Text(
              'Simulate IoT Data Streams',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
            ),
             const SizedBox(height: 8),
            Text(
              'Push random updates to Firestore to test real-time dashboard reactivity.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            
            ElevatedButton.icon(
              onPressed: _isSimulating ? null : _simulateRandomUpdate,
              icon: const Icon(Icons.update),
              label: const Text('Push Single Random Update'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 16),
             ElevatedButton.icon(
              onPressed: _toggleLiveSimulation,
               icon: Icon(_isSimulating ? Icons.stop : Icons.play_arrow),
              label: Text(_isSimulating ? 'Stop Live Traffic' : 'Start Live Traffic Stream'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: _isSimulating ? Colors.red : Colors.green,
                foregroundColor: Colors.white
              ),
            ),
            
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Activity Log:', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _log,
                    style: const TextStyle(fontFamily: 'Courier', color: Colors.greenAccent, fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
