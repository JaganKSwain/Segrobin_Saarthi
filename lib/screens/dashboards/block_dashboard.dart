import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/waste_data_service.dart';
import '../../utils/odisha_data.dart';
import 'dashboard_widgets.dart';

class BlockDashboard extends StatelessWidget {
  const BlockDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthService>().currentUser;
    final blockName = user?.block ?? 'Unknown Block';
    final districtName = user?.district ?? 'Unknown District';
    final dataService = Provider.of<WasteDataService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<WasteMetrics>(
        stream: dataService.getMetricsStream('Block', blockName, districtName),
        builder: (context, snapshot) {
          final metrics = snapshot.data ?? WasteMetrics.zero();

          return SingleChildScrollView(
            child: Column(
              children: [
                DashboardHeader(
                  title: blockName,
                  subtitle: '$districtName - Local Administration',
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF43A047)]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Waste Collected Today',
                              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${metrics.dailyWasteTonnes.toStringAsFixed(1)} Tonnes',
                              style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                       const SizedBox(height: 16),
                       Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Compliance',
                              value: '${metrics.householdCompliance.toInt()}%',
                              icon: Icons.check_circle_outline,
                              color: Colors.teal,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: StatCard(
                              title: 'Segregation',
                              value: '${metrics.segregatedPercentage.toInt()}%',
                              icon: Icons.recycling,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      WasteTrendChart(
                        monthlyData: metrics.monthlyTrend.isEmpty ? [0,0,0,0,0,0] : metrics.monthlyTrend,
                        barColor: Colors.teal,
                      ),
                       const SizedBox(height: 16),
                      PieChartCard(
                        wetWaste: metrics.wetWasteTonnes,
                        dryWaste: metrics.dryWasteTonnes,
                        hazardousWaste: metrics.hazardousWasteTonnes,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}
