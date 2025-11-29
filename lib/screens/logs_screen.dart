import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/log_controller.dart';
import '../models/log_entry.dart';
import '../widgets/log_card.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  String _filterBinType = 'all';
  String _filterEventType = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Logs'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('All Bins', 'all', _filterBinType, (val) => setState(() => _filterBinType = val)),
                const SizedBox(width: 8),
                _buildFilterChip('Organic', 'organic', _filterBinType, (val) => setState(() => _filterBinType = val)),
                const SizedBox(width: 8),
                _buildFilterChip('Recyclable', 'recyclable', _filterBinType, (val) => setState(() => _filterBinType = val)),
                const SizedBox(width: 8),
                _buildFilterChip('Hazardous', 'hazardous', _filterBinType, (val) => setState(() => _filterBinType = val)),
                const SizedBox(width: 16),
                Container(width: 1, height: 30, color: Colors.grey),
                const SizedBox(width: 16),
                _buildFilterChip('All Events', 'all', _filterEventType, (val) => setState(() => _filterEventType = val)),
                const SizedBox(width: 8),
                _buildFilterChip('Full', 'full', _filterEventType, (val) => setState(() => _filterEventType = val)),
                const SizedBox(width: 8),
                _buildFilterChip('Empty', 'empty', _filterEventType, (val) => setState(() => _filterEventType = val)),
              ],
            ),
          ),
        ),
      ),
      body: Consumer<LogController>(
        builder: (context, controller, child) {
          return StreamBuilder<List<LogEntry>>(
            stream: controller.logsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              var logs = snapshot.data!;

              // Apply filters
              if (_filterBinType != 'all') {
                logs = logs.where((log) => log.binId == _filterBinType).toList();
              }
              if (_filterEventType != 'all') {
                logs = logs.where((log) => log.eventType == _filterEventType).toList();
              }

              if (logs.isEmpty) {
                return const Center(child: Text('No logs found'));
              }

              return ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  return LogCard(log: logs[index]);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, String groupValue, Function(String) onSelected) {
    final isSelected = value == groupValue;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) onSelected(value);
      },
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected 
            ? Theme.of(context).colorScheme.onPrimaryContainer 
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
