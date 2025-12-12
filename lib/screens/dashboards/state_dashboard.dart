import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/waste_data_service.dart';
import '../../utils/odisha_data.dart';
import 'dashboard_widgets.dart';

class StateDashboard extends StatelessWidget {
  const StateDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // Generate dummy state metrics for initial load/error state,
    // in a real prod app we'd show a loader.
    final dataService = Provider.of<WasteDataService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<WasteMetrics>(
        stream: dataService.getMetricsStream('State', 'Odisha'),
        builder: (context, snapshot) {
          final stateMetrics = snapshot.data ?? WasteMetrics.zero();
          
          return SingleChildScrollView(
            child: Column(
              children: [
                const DashboardHeader(
                  title: 'State Dashboard',
                  subtitle: 'Odisha - Waste Management Overview',
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Total Waste Today',
                              value: '${stateMetrics.dailyWasteTonnes.toInt()} T',
                              icon: Icons.delete_outline,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: StatCard(
                              title: 'Avg Segregation',
                              value: '${stateMetrics.segregatedPercentage.toInt()}%',
                              icon: Icons.pie_chart_outline,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      WasteTrendChart(
                        monthlyData: stateMetrics.monthlyTrend.isEmpty 
                            ? [0,0,0,0,0,0] 
                            : stateMetrics.monthlyTrend,
                        barColor: const Color(0xFF2E7D32),
                      ),
                      const SizedBox(height: 16),
                      PieChartCard(
                        wetWaste: stateMetrics.wetWasteTonnes,
                        dryWaste: stateMetrics.dryWasteTonnes,
                        hazardousWaste: stateMetrics.hazardousWasteTonnes,
                      ),
                      const SizedBox(height: 24),
                      // List of Districts (Static list but could be streamed too if we had a collection group query)
                      /* In this demo, the districts list below fetches static dummy data individually 
                         to avoid too many reads. In a full implementation, we'd query the 'waste_metrics'
                         collection where ID starts with 'dist_' to fill this list dynamically. */
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'District Performance (Snapshot)',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 5, // Show top 5 for demo
                        separatorBuilder: (ctx, i) => const Divider(),
                        itemBuilder: (ctx, i) {
                          final district = OdishaData.districts[i];
                          
                          return StreamBuilder<WasteMetrics>(
                            stream: dataService.getMetricsStream('District', district),
                            builder: (context, snapshot) {
                              final distMetrics = snapshot.data ?? WasteMetrics.zero();
                              
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green.shade100,
                                  child: Text('${i + 1}'),
                                ),
                                title: Text(district),
                                subtitle: Text('Compliance: ${distMetrics.householdCompliance.toInt()}%'),
                                trailing: Text(
                                  '${distMetrics.dailyWasteTonnes.toInt()} T',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              );
                            }
                          );
                        },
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
