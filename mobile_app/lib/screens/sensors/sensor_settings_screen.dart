import 'package:flutter/material.dart';

import '../../models/app_setting.dart';
import '../../services/setting_service.dart';
import '../../theme/app_theme.dart';

/// Halaman pengaturan ambang batas sensor.
///
/// Backend baru menyediakan GET /api/settings (baca). Belum ada endpoint
/// penyimpanan, jadi halaman ini menampilkan nilai tersimpan dan menolak
/// menyimpan dengan pesan yang jujur, bukan klaim berhasil.
class SensorSettingsScreen extends StatefulWidget {
  const SensorSettingsScreen({super.key, this.settingService});

  final SettingService? settingService;

  @override
  State<SensorSettingsScreen> createState() => _SensorSettingsScreenState();
}

class _SensorSettingsScreenState extends State<SensorSettingsScreen> {
  static const _fields = <String, _FieldSpec>{
    'sensor.ph.min': _FieldSpec('pH minimum', 0, 14),
    'sensor.ph.max': _FieldSpec('pH maksimum', 0, 14),
    'sensor.tds.min': _FieldSpec('TDS minimum (ppm)', 0, 5000),
    'sensor.tds.max': _FieldSpec('TDS maksimum (ppm)', 0, 5000),
    'sensor.temp.min': _FieldSpec('Suhu minimum (°C)', -10, 60),
    'sensor.temp.max': _FieldSpec('Suhu maksimum (°C)', -10, 60),
  };

  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  late final SettingService _service = widget.settingService ?? SettingService();
  bool _loading = true;
  bool _failed = false;
  Map<String, String> _stored = const {};

  @override
  void initState() {
    super.initState();
    for (final key in _fields.keys) {
      _controllers[key] = TextEditingController();
    }
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final List<AppSetting> rows = await _service.list();
      if (!mounted) return;
      setState(() {
        _stored = {for (final row in rows) row.key: row.value ?? ''};
        for (final entry in _fields.entries) {
          _controllers[entry.key]!.text = _stored[entry.key] ?? '';
        }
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

  Future<void> _confirmSave() async {
    if (!_formKey.currentState!.validate()) return;

    final minPh = double.tryParse(_controllers['sensor.ph.min']!.text);
    final maxPh = double.tryParse(_controllers['sensor.ph.max']!.text);
    if (minPh != null && maxPh != null && minPh >= maxPh) {
      _showMessage('Batas pH minimum harus lebih kecil dari maksimum.');
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Belum dapat disimpan'),
        content: const Text(
          'Server baru menyediakan pembacaan pengaturan (GET /api/settings). '
          'Endpoint untuk menyimpan ambang batas belum ada, jadi nilai ini tidak dikirim.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Mengerti')),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengaturan Sensor', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
      ),
      body: _buildBody(),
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

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _InfoCard(),
          const SizedBox(height: 12),
          ..._fields.entries.map((entry) => _field(entry.key, entry.value)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _confirmSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Nilai yang tampil berasal dari GET /api/settings. Baris kosong berarti server belum menyimpan ambang batas tersebut.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _field(String key, _FieldSpec spec) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: _controllers[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(
          labelText: spec.label,
          hintText: 'Belum ada nilai',
          filled: true,
          fillColor: AppColors.inputFill,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty) return null;
          final parsed = double.tryParse(text);
          if (parsed == null) return 'Masukkan angka';
          if (parsed < spec.min || parsed > spec.max) {
            return 'Harus antara ${spec.min.toStringAsFixed(0)} dan ${spec.max.toStringAsFixed(0)}';
          }
          return null;
        },
      ),
    );
  }
}

class _FieldSpec {
  const _FieldSpec(this.label, this.min, this.max);

  final String label;
  final double min;
  final double max;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ambang batas sensor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          SizedBox(height: 6),
          Text(
            'Penyimpanan pengaturan belum tersedia di server. Anda dapat melihat nilai yang tersimpan, '
            'tetapi perubahan belum bisa dikirim.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
