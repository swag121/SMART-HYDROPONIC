import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/sensor_threshold.dart';
import '../../services/sensor_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `pengaturan sensor.png` (412x921).
///
/// Terukur pada PNG: judul y65 x58; "Atur Ambang Batas" y110 x32; subjudul
/// y131; tiga kartu x32..381 (350x142) di y160, 314, 468; label MIN/MAKS y+41;
/// kotak isian y+66 (kiri x47 w147, kanan x205 w160, h53, isi #F6F8F5);
/// baris reset x33..380 y626..665; tombol x32..381 y684..731; keterangan y744.
class SensorSettingsScreen extends StatefulWidget {
  const SensorSettingsScreen({super.key, this.deviceId, this.sensorService});

  /// Perangkat yang ambang batasnya diatur. Null = layar tanpa perangkat:
  /// semua isian nonaktif, bukan menyimpan ke perangkat acak.
  final int? deviceId;
  final SensorService? sensorService;

  @override
  State<SensorSettingsScreen> createState() => _SensorSettingsScreenState();
}

class _Spec {
  const _Spec(this.key, this.title, this.unit, this.low, this.high);

  final String key;
  final String title;
  final String unit;
  final double low;
  final double high;
}

class _SensorSettingsScreenState extends State<SensorSettingsScreen> {
  static const _specs = [
    _Spec('ph', 'pH Air', 'pH', 0, 14),
    _Spec('tds', 'TDS Nutrisi', 'ppm', 0, 5000),
    _Spec('temp', 'Suhu Air', '°C', -10, 60),
  ];

  late final SensorService _service = widget.sensorService ?? SensorService();
  final Map<String, TextEditingController> _fields = {};

  bool _memuat = true;
  String? _galat;
  bool _busy = false;

  /// Rute bernama `/sensor-settings` membawa {id} dari Detail Perangkat.
  int? _deviceId;
  bool _argsLoaded = false;

  bool get _aktif => _deviceId != null && _galat == null && !_memuat;

  @override
  void initState() {
    super.initState();
    for (final spec in _specs) {
      _fields['${spec.key}.min'] = TextEditingController();
      _fields['${spec.key}.max'] = TextEditingController();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) _deviceId = args['id'] as int?;
    _deviceId ??= widget.deviceId;
    _muat();
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _muat() async {
    final deviceId = _deviceId;
    if (deviceId == null) {
      setState(() => _memuat = false);
      return;
    }

    setState(() {
      _memuat = true;
      _galat = null;
    });

    try {
      final rows = await _service.getThresholds(deviceId);
      if (!mounted) return;
      setState(() {
        for (final spec in _specs) {
          final row = rows[spec.key];
          _fields['${spec.key}.min']!.text = _angka(row?.min);
          _fields['${spec.key}.max']!.text = _angka(row?.max);
        }
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _galat = _pesan(e);
      });
    }
  }

  static String _angka(double? v) {
    if (v == null) return '';
    return v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  static String _pesan(Object e) => e.toString().replaceFirst('ApiException: ', '');

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: DColor.danger),
    );
  }

  /// Validasi seluruh isian; null = ada yang salah (pesan sudah tampil).
  List<SensorThreshold>? _validasi() {
    final rows = <SensorThreshold>[];

    for (final spec in _specs) {
      final minText = _fields['${spec.key}.min']!.text.trim();
      final maxText = _fields['${spec.key}.max']!.text.trim();
      final min = minText.isEmpty ? null : double.tryParse(minText);
      final max = maxText.isEmpty ? null : double.tryParse(maxText);

      if ((minText.isNotEmpty && min == null) ||
          (maxText.isNotEmpty && max == null)) {
        _toast('${spec.title}: isi dengan angka, atau kosongkan.');
        return null;
      }
      for (final value in [min, max]) {
        if (value != null && (value < spec.low || value > spec.high)) {
          _toast('${spec.title} harus antara ${_angka(spec.low)} dan ${_angka(spec.high)}.');
          return null;
        }
      }
      if (min != null && max != null && min >= max) {
        _toast('${spec.title}: minimum harus lebih kecil dari maksimum.');
        return null;
      }

      rows.add(SensorThreshold(sensor: spec.key, min: min, max: max));
    }

    return rows;
  }

  Future<void> _simpan() async {
    final deviceId = _deviceId;
    if (deviceId == null || _busy) return;

    final rows = _validasi();
    if (rows == null) return;

    setState(() => _busy = true);
    try {
      await _service.saveThresholds(deviceId, rows);
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ambang batas tersimpan di server.'),
          backgroundColor: DColor.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast(_pesan(e));
    }
  }

  Future<void> _reset() async {
    final deviceId = _deviceId;
    if (deviceId == null || _busy) return;

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset ambang batas?'),
        content: const Text(
          'Tiga ambang batas milik perangkat ini akan dikosongkan. '
          'Setelah itu perangkat memakai bawaannya sendiri.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _service.saveThresholds(deviceId, [
        for (final spec in _specs) SensorThreshold(sensor: spec.key),
      ]);
      if (!mounted) return;
      setState(() {
        _busy = false;
        for (final c in _fields.values) {
          c.clear();
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ambang batas dikosongkan di server.'),
          backgroundColor: DColor.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast(_pesan(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DColor.bg,
      body: ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(height: 800, children: [
          DBack(x: 27, y: 63),
          const DText('Pengaturan Sensor',
              x: 58, y: 65, size: 18, weight: FontWeight.w700, color: DColor.ink),
          const DText('Atur Ambang Batas',
              x: 32, y: 110, size: 14, weight: FontWeight.w600,
              color: DColor.inkDeep),
          const DText('Tentukan rentang aman dan notifikasi tiap sensor.',
              x: 33, y: 131, size: 11, color: DColor.inkSoft, width: 350),
          for (var i = 0; i < _specs.length; i++)
            ..._kartu(_specs[i], 160 + i * 154),
          _barisReset(),
          DButton(
            x: 32,
            y: 684,
            width: 349,
            height: 47,
            radius: 24,
            label: _busy ? 'Menyimpan…' : 'Simpan Pengaturan',
            onPressed: _aktif && !_busy ? _simpan : null,
          ),
          const DText(
            'Perubahan ambang batas akan digunakan untuk mendeteksi\n'
            'kondisi sensor dan mengirim notifikasi.',
            x: 47,
            y: 744,
            width: 318,
            size: 9,
            maxLines: 2,
            lineHeight: 1.55,
            align: TextAlign.center,
            color: DColor.hintFaint,
          ),
          if (_deviceId == null)
            const DText('Pilih perangkat dulu untuk mengatur ambang batas.',
                x: 33, y: 780, size: 9.5, color: DColor.danger),
          if (_galat != null)
            DText(_galat!, x: 33, y: 780, width: 300, size: 9.5,
                color: DColor.danger),
        ]),
      ),
    );
  }

  List<Widget> _kartu(_Spec spec, double y) {
    return [
      DBox(x: 32, y: y, width: 300, height: 142, radius: 16),
      DText(spec.title,
          x: 49, y: y + 16, size: 13, weight: FontWeight.w600,
          color: DColor.cardTitle),
      DText('NILAI MINIMUM',
          x: 49, y: y + 41, size: 8.5, weight: FontWeight.w600,
          letterSpacing: 0.4, color: DColor.muted),
      DText('NILAI MAKSIMUM',
          x: 207, y: y + 41, size: 8.5, weight: FontWeight.w600,
          letterSpacing: 0.4, color: DColor.muted),
      _isian('${spec.key}.min', 47, y + 66, 147, spec),
      _isian('${spec.key}.max', 205, y + 66, 160, spec),
    ];
  }

  Widget _isian(String field, double x, double y, double width, _Spec spec) {
    return DField(
      x: x,
      y: y,
      width: width,
      height: 53,
      controller: _fields[field]!,
      hint: 'Belum diatur',
      readOnly: !_aktif,
      keyboard: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]'))],
      suffix: spec.unit,
      fillColor: const Color(0xFFF6F8F5),
      borderColor: const Color(0xFFE6ECE6),
    );
  }

  Widget _barisReset() {
    return Positioned(
      left: 33,
      top: 626,
      width: 347,
      height: 39,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _aktif && !_busy ? _reset : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              SizedBox(width: 16),
              Icon(Icons.refresh, size: 16, color: DColor.greenText),
              SizedBox(width: 8),
              // Expanded + ellipsis: pada skala teks 1,3/1,5 label ini
              // melebihi lebar 347 px dan dulu melempar RenderFlex overflow.
              Expanded(
                child: Text('Reset ke Default Tanaman',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: DColor.greenText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
