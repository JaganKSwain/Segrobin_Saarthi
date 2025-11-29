import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/manual_segregation_controller.dart';
import '../services/mqtt_service.dart';

class ManualSegregationScreen extends StatelessWidget {
  const ManualSegregationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual Segregation Required'),
        automaticallyImplyLeading: false, // Prevent going back without decision
      ),
      body: Consumer<ManualSegregationController>(
        builder: (context, controller, child) {
          final request = controller.currentRequest;
          if (request == null) {
            // Should not happen if navigated correctly, but handle gracefully
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No pending request.'),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Unidentified Waste Detected',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (request.imageUrl != null)
                  Expanded(
                    child: Image.network(
                      request.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image, size: 100)),
                    ),
                  )
                else
                  const Expanded(
                    child: Center(
                      child: Icon(Icons.image_not_supported, size: 100, color: Colors.grey),
                    ),
                  ),
                const SizedBox(height: 20),
                const Text(
                  'Please identify the waste type:',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                _buildDecisionButton(context, 'Organic', Colors.green),
                const SizedBox(height: 10),
                _buildDecisionButton(context, 'Recyclable', Colors.blue),
                const SizedBox(height: 10),
                _buildDecisionButton(context, 'Hazardous', Colors.red),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDecisionButton(BuildContext context, String type, Color color) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        onPressed: () {
          final controller = context.read<ManualSegregationController>();
          final mqttService = context.read<MqttService>();
          
          controller.submitDecision(mqttService, type.toLowerCase());
          Navigator.pop(context);
        },
        child: Text(type, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
