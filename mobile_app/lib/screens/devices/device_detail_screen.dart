import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class DeviceDetailScreen extends StatelessWidget {
  const DeviceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Retrieve arguments passed during navigation
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? deviceName = args?['name'];
    final String? deviceId = args?['id'];
    final bool? isOnline = args?['online'];

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Perangkat')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (deviceName != null) ...[
              Text(deviceName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOnline == true ? AppColors.success.withOpacity(0.1) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isOnline == true ? 'Online' : 'Offline',
                      style: TextStyle(color: isOnline == true ? AppColors.success : AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ] else ...[
              const Text('Detail perangkat tidak tersedia', style: AppTextStyles.bodyMedium),
            ],
            const SizedBox(height: 24),
            const Text('Parameter Sensor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSensorRow('pH', '6.5', Colors.teal),
            _buildSensorRow('TDS', '850 PPM', Colors.blue),
            _buildSensorRow('Suhu', '24.5°C', Colors.orange),
            const Spacer(),
            const Text('MODE DEMO: Data sensor simulasi', style: TextStyle(color: AppColors.warning, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: AppColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
