import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/incentive_controller.dart';
import '../models/incentive_record.dart';
import '../widgets/summary_card.dart';

class IncentivesScreen extends StatelessWidget {
  const IncentivesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Incentives & Earnings'),
        centerTitle: true,
      ),
      body: Consumer<IncentiveController>(
        builder: (context, controller, child) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: StreamBuilder<double>(
                          stream: controller.currentWeightStream,
                          builder: (context, snapshot) {
                            final weight = snapshot.data ?? 0.0;
                            return SummaryCard(
                              title: 'Current Weight',
                              value: '${weight.toStringAsFixed(2)} kg',
                              icon: Icons.scale,
                              color: Colors.blue,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StreamBuilder<double>(
                          stream: controller.currentWeightStream,
                          builder: (context, snapshot) {
                            final weight = snapshot.data ?? 0.0;
                            final amount = weight * 12;
                            return SummaryCard(
                              title: 'Est. Earnings',
                              value: '₹${amount.toStringAsFixed(2)}',
                              icon: Icons.currency_rupee,
                              color: Colors.green,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Total Earnings
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: StreamBuilder<Map<String, dynamic>>(
                    stream: controller.userSummaryStream,
                    builder: (context, snapshot) {
                      final total = snapshot.data?['totalEarned'] ?? 0.0;
                      return SummaryCard(
                        title: 'Total Earnings',
                        value: '₹${total.toStringAsFixed(2)}',
                        icon: Icons.account_balance_wallet,
                        color: Colors.purple,
                      );
                    },
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                // History List
                StreamBuilder<List<IncentiveRecord>>(
                  stream: controller.incentivesStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Text('Error: ${snapshot.error}');
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    final records = snapshot.data!;
                    if (records.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No transactions yet.'));

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.green,
                            child: Icon(Icons.check, color: Colors.white),
                          ),
                          title: Text('Recycled ${record.weightKg.toStringAsFixed(2)} kg'),
                          subtitle: Text(DateFormat('MMM d, h:mm a').format(record.timestamp)),
                          trailing: Text(
                            '+ ₹${record.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
