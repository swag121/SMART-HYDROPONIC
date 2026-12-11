import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Perangkat', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.wifiSetup),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDeviceCard(context, 'Kebun Mary', 'ESP32-HYDRO-001', true),
          _buildDeviceCard(context, 'Bibit Tomat', 'ESP32-HYDRO-002', false),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'MODE DEMO: Daftar perangkat simulasi.',
              style: TextStyle(color: AppColors.warning, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(BuildContext context, String name, String id, bool isOnline) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOnline ? AppColors.primary.withValues(alpha: 0.1) : Colors.grey.shade200,
          child: Icon(Icons.router, color: isOnline ? AppColors.primary : Colors.grey),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(id),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isOnline ? AppColors.success.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            isOnline ? 'Online' : 'Offline',
            style: TextStyle(color: isOnline ? AppColors.success : AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        onTap: () => Navigator.pushNamed(context, AppRoutes.deviceDetail, arguments: {'name': name, 'id': id, 'online': isOnline}),
      ),
    );
  }
}
