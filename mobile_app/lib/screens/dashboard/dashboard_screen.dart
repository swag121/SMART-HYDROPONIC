import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/sensor_data.dart';
import '../../services/sensor_service.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.sensorService});

  final SensorService? sensorService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final SensorService _sensorService = widget.sensorService ?? SensorService();
  SensorData? _latest;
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
      final reading = await _sensorService.getLatestReading();
      if (!mounted) return;
      setState(() {
        _latest = reading;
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

  String get _statusLabel {
    if (_loading) return 'Memuat data';
    if (_failed) return 'Gagal terhubung ke server';
    return _latest == null ? 'Belum terhubung' : 'Terhubung';
  }

  String get _sensorSubtitle {
    if (_loading) return 'Memuat data sensor';
    if (_failed) return 'Tarik ke bawah untuk ulang';
    final recordedAt = _latest?.recordedAt;
    if (recordedAt == null) return 'Belum ada data sensor';
    return 'Data ${DateFormat('HH:mm').format(recordedAt.toLocal())}';
  }

  String _value(double? value, String unit) =>
      value == null ? '--' : '${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}$unit';

  Color _colorFor(double? value) => value == null ? AppColors.warning : AppColors.success;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Smart Hydroponic', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            constraints: const BoxConstraints(maxWidth: 132),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
            child: Text(
              _statusLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Status card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: AppColors.primaryDark,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Icon(_latest == null ? Icons.wifi_off : Icons.wifi, color: Colors.white, size: 36),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Status Sistem', style: TextStyle(color: Colors.white70, fontSize: 14)),
                          Text(_statusLabel, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(_sensorSubtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Monitoring Sensor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            // Sensor grid
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 162,
              ),
              children: [
                _buildSensorCard('pH Air', _value(_latest?.ph, ''), _sensorSubtitle, Icons.science, _colorFor(_latest?.ph)),
                _buildSensorCard('TDS / Nutrisi', _value(_latest?.tds, ' ppm'), _sensorSubtitle, Icons.water_drop, _colorFor(_latest?.tds)),
                _buildSensorCard('Suhu Air', _value(_latest?.waterTemp, ' °C'), _sensorSubtitle, Icons.thermostat, _colorFor(_latest?.waterTemp)),
                _buildSensorCard('Suhu Udara', _value(_latest?.airTemp, ' °C'), _sensorSubtitle, Icons.cloud, _colorFor(_latest?.airTemp)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
              Icon(icon, color: color, size: 24),
            ],
          ),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
