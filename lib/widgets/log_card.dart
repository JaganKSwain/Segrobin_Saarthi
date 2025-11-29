import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/log_entry.dart';
import 'glass_container.dart';
import 'dart:io' show Platform;

class LogCard extends StatelessWidget {
  final LogEntry log;

  const LogCard({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;
    final dateFormat = DateFormat('MMM d, h:mm a');

    final content = ListTile(
      leading: CircleAvatar(
        backgroundColor: log.eventType == 'full' ? Colors.red.shade100 : Colors.green.shade100,
        child: Icon(
          log.eventType == 'full' ? Icons.warning : Icons.check_circle,
          color: log.eventType == 'full' ? Colors.red : Colors.green,
        ),
      ),
      title: Text('${log.binId.toUpperCase()} - ${log.eventType.toUpperCase()}'),
      subtitle: Text(dateFormat.format(log.timestamp)),
      trailing: log.weight != null
          ? Text('${log.weight!.toStringAsFixed(2)} kg', style: const TextStyle(fontWeight: FontWeight.bold))
          : Text('Level: ${log.level}%'),
    );

    if (isIOS) {
      return GlassContainer(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(0), // ListTile has padding
        color: Theme.of(context).colorScheme.surface,
        child: content,
      );
    } else {
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: content,
      );
    }
  }
}
