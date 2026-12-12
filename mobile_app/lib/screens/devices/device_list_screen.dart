import 'package:flutter/material.dart';
import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class DeviceListScreen extends StatefulWidget {
  const DeviceListScreen({super.key, this.deviceService});

  final DeviceService? deviceService;

  @override
  State<DeviceListScreen> createState() => _DeviceListScreenState();
}

class _DeviceListScreenState extends State<DeviceListScreen> {
  late final DeviceService _deviceService = widget.deviceService ?? DeviceService();
  List<Device> _devices = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final devices = await _deviceService.list();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Perangkat', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.textPrimary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.wifiSetup),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_failed) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 80),
          const Icon(Icons.cloud_off, size: 40, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          const Text(
            'Tidak dapat terhubung ke server',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(onPressed: _load, child: const Text('Coba lagi')),
          ),
        ],
      );
    }

    if (_devices.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDeviceCard(context, 'Belum ada perangkat', '--', false),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Belum ada perangkat terhubung',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final device in _devices)
          _buildDeviceCard(
            context,
            device.name,
            device.ipAddress ?? 'ID ${device.id}',
            device.isOnline,
          ),
      ],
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
            isOnline ? 'Online' : 'Belum terhubung',
            style: TextStyle(color: isOnline ? AppColors.success : AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        onTap: () => Navigator.pushNamed(context, AppRoutes.deviceDetail, arguments: {'name': name, 'id': id, 'online': isOnline}),
      ),
    );
  }
}
