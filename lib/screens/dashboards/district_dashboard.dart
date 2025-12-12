import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/waste_data_service.dart';
import '../../utils/odisha_data.dart';
import 'dashboard_widgets.dart';

class DistrictDashboard extends StatelessWidget {
  const DistrictDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthService>().currentUser;
    final districtName = user?.district ?? 'Unknown District';
    final dataService = Provider.of<WasteDataService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<WasteMetrics>(
        stream: dataService.getMetricsStream('District', districtName),
        builder: (context, snapshot) {
          final districtMetrics = snapshot.data ?? WasteMetrics.zero();

          return SingleChildScrollView(
            child: Column(
              children: [
                DashboardHeader(
                  title: '$districtName Dashboard',
                  subtitle: 'District Waste Management Status',
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                       Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Household Compliance',
                              value: '${districtMetrics.householdCompliance.toInt()}%',
                              icon: Icons.home_work_outlined,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: StatCard(
                              title: 'Segregation',
                              value: '${districtMetrics.segregatedPercentage.toInt()}%',
                              icon: Icons.pie_chart,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      WasteTrendChart(
                        monthlyData: districtMetrics.monthlyTrend.isEmpty ? [0,0,0,0,0,0] : districtMetrics.monthlyTrend,
                        barColor: Colors.blueAccent,
                      ),
                      const SizedBox(height: 16),
                      PieChartCard(
                        wetWaste: districtMetrics.wetWasteTonnes,
                        dryWaste: districtMetrics.dryWasteTonnes,
                        hazardousWaste: districtMetrics.hazardousWasteTonnes,
                      ),
                      const SizedBox(height: 24),
                       Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Block / Municipality Overview',
                         style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // List blocks
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: OdishaData.getBlocksForDistrict(districtName).length,
                        itemBuilder: (ctx, i) {
                          final block = OdishaData.getBlocksForDistrict(districtName)[i];
                          
                          return StreamBuilder<WasteMetrics>(
                            stream: dataService.getMetricsStream('Block', block, districtName),
                            builder: (context, snapshot) {
                              final blockMetrics = snapshot.data ?? WasteMetrics.zero();
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                 child: ListTile(
                                  title: Text(block),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: blockMetrics.householdCompliance > 75 ? Colors.green.shade100 : Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${blockMetrics.householdCompliance.toInt()}% Compliance',
                                      style: TextStyle(
                                        color: blockMetrics.householdCompliance > 75 ? Colors.green.shade800 : Colors.orange.shade800,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12
                                      ),
                                    ),
                                  ),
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
