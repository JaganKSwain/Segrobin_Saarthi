import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../models/bin_level.dart';
import 'glass_container.dart';
import 'dart:io' show Platform;

class BinCard extends StatelessWidget {
  final BinLevel bin;

  const BinCard({super.key, required this.bin});

  Color getStatusColor(String status) {
    switch (status) {
      case 'full':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  IconData getBinIcon(String binId) {
    switch (binId) {
      case 'organic':
        return Icons.eco;
      case 'recyclable':
        return Icons.recycling;
      case 'hazardous':
        return Icons.dangerous;
      default:
        return Icons.delete;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;
    final color = getStatusColor(bin.status);
    final percent = bin.level / 100.0;

    final content = Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(getBinIcon(bin.binId), size: 40, color: color),
          const SizedBox(height: 16),
          CircularPercentIndicator(
            radius: 60.0,
            lineWidth: 10.0,
            percent: percent > 1.0 ? 1.0 : percent,
            center: Text(
              "${bin.level}%",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
            ),
            progressColor: color,
            backgroundColor: color.withValues(alpha: 0.2),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
          ),
          const SizedBox(height: 16),
          Text(
            bin.binId.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            bin.status.toUpperCase(),
            style: TextStyle(color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );

    if (isIOS) {
      return GlassContainer(
        margin: const EdgeInsets.all(8),
        color: Theme.of(context).colorScheme.surface,
        child: content,
      );
    } else {
      return Card(
        elevation: 4,
        margin: const EdgeInsets.all(8),
        child: content,
      );
    }
  }
}
