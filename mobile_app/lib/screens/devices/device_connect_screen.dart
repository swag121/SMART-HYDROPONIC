import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class DeviceConnectScreen extends StatefulWidget {
  const DeviceConnectScreen({super.key});

  @override
  State<DeviceConnectScreen> createState() => _DeviceConnectScreenState();
}

class _DeviceConnectScreenState extends State<DeviceConnectScreen> {
  final _ssidController = TextEditingController();
  final _passController = TextEditingController();

  @override
  void dispose() {
    _ssidController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve arguments passed during navigation
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? deviceName = args?['name'];
    final String? deviceId = args?['id'];

    return Scaffold(
      appBar: AppBar(title: const Text('Koneksi Perangkat')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Langkah 2: Konfigurasi Perangkat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Masukkan detail perangkat ESP32 yang baru dihubungkan.', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 32),
            TextField(
              controller: _ssidController,
              decoration: const InputDecoration(labelText: 'Nama Perangkat', prefixIcon: Icon(Icons.devices)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata Sandi Perangkat', prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // DEMO: Simulasi koneksi berhasil
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('DEMO: Perangkat terhubung (simulasi).'),
                    backgroundColor: Color(0xFF2E7D32),
                  ),
                );
                // Navigate to dashboard after simulated success
                Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Koneksi Perangkat'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Lewati'),
            ),
          ],
        ),
      ),
    );
  }
}
