import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/bin_controller.dart';
import '../models/bin_level.dart';
import '../widgets/bin_card.dart';

class BinsScreen extends StatelessWidget {
  const BinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Bin Levels'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<BinController>(
        builder: (context, controller, child) {
          return StreamBuilder<List<BinLevel>>(
            stream: controller.binLevelsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final bins = snapshot.data!;
              if (bins.isEmpty) {
                return const Center(child: Text('No bin data available'));
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: bins.length,
                itemBuilder: (context, index) {
                  return BinCard(bin: bins[index]);
                },
              );
            },
          );
        },
      ),
    );
  }
}
