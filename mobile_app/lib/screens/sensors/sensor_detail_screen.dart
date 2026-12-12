import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/sensor_data.dart';
import '../../services/sensor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sensor_chart_widget.dart';

class SensorDetailScreen extends StatefulWidget {
  const SensorDetailScreen({
    super.key,
    this.sensorService,
    this.deviceId,
    this.deviceName,
  });

  final SensorService? sensorService;
  final int? deviceId;
  final String? deviceName;

  @override
  State<SensorDetailScreen> createState() => _SensorDetailScreenState();
}

class _SensorDetailScreenState extends State<SensorDetailScreen> {
  late final SensorService _sensorService = widget.sensorService ?? SensorService();
  final List<SensorData> _history = [];
  bool _loading = true;
  bool _failed = false;
  bool _argsLoaded = false;
  int? _deviceId;
  String? _deviceName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _deviceId = args['id'] as int?;
      _deviceName = args['name'] as String?;
    }
    _deviceId ??= widget.deviceId;
    _deviceName ??= widget.deviceName;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final rows = await _sensorService.getHistory(deviceId: _deviceId, limit: 30);
      if (!mounted) return;
      setState(() {
        _history
          ..clear()
          ..addAll(rows);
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

  SensorData? get _latest => _history.isEmpty ? null : _history.first;

  String get _statusLabel {
    if (_loading) return 'Memuat data sensor';
    if (_failed) return 'Gagal terhubung ke server';
    return _latest == null ? 'Belum terhubung' : 'Terhubung';
  }

  String get _lastReading {
    final recordedAt = _latest?.recordedAt;
    if (recordedAt == null) return 'Belum ada data sensor';
    return DateFormat('dd MMM yyyy, HH:mm').format(recordedAt.toLocal());
  }

  String _value(double? value, String unit) =>
      value == null ? '--' : '${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}$unit';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Sensor', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
      ),
      body: RefreshIndicator(onRefresh: _load, child: _buildBody()),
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
          Center(child: TextButton(onPressed: _load, child: const Text('Coba lagi'))),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _identityCard(),
        const SizedBox(height: 12),
        _valuesCard(),
        const SizedBox(height: 12),
        SensorChartWidget(title: 'Riwayat pH', history: _history, parameter: 'ph'),
        const SizedBox(height: 12),
        const Text(
          'Sumber data: ESP32 melalui REST API. Nilai hanya diisi jika perangkat mengirim pembacaan.',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _identityCard() {
    final online = _latest != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _deviceName ?? 'Perangkat belum dipilih',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: online ? AppColors.success.withValues(alpha: 0.12) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: online ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow('Jenis data', 'pH, TDS, suhu air'),
          _infoRow('Pembacaan terakhir', _lastReading),
        ],
      ),
    );
  }

  Widget _valuesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nilai terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          _infoRow('pH Air', _value(_latest?.ph, '')),
          _infoRow('TDS / Nutrisi', _value(_latest?.tds, ' ppm')),
          _infoRow('Suhu Air', _value(_latest?.waterTemp, ' °C')),
          _infoRow('Suhu Udara', _value(_latest?.airTemp, ' °C')),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
