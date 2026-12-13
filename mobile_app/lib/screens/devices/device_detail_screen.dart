import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';

class DeviceDetailScreen extends StatelessWidget {
  const DeviceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? deviceName = args?['name'];
    final int? deviceId = args?['id'];
    final bool? isOnline = args?['online'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Perangkat', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (deviceName != null) ...[
            Text(deviceName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOnline == true ? AppColors.success.withValues(alpha: 0.12) : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isOnline == true ? 'Online' : 'Belum terhubung',
                    style: TextStyle(
                      color: isOnline == true ? AppColors.success : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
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
          const Text('Data sensor perangkat ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          _actionCard(
            context,
            icon: Icons.show_chart,
            title: 'Detail Sensor',
            subtitle: 'Nilai terbaru dan riwayat pembacaan',
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.sensorDetail,
              arguments: {'id': deviceId, 'name': deviceName},
            ),
          ),
          const SizedBox(height: 8),
          _actionCard(
            context,
            icon: Icons.tune,
            title: 'Pengaturan Sensor',
            subtitle: 'Ambang batas pH, TDS, dan suhu',
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.sensorSettings,
              arguments: {'id': deviceId, 'name': deviceName},
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
