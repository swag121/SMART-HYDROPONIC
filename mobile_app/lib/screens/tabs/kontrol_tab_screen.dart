import 'package:flutter/material.dart';

import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../services/token_store.dart';
import '../../services/api_client.dart';
import '../../utils/relative_time.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';
import '../../widgets/pump_off_dialog.dart';

/// Tab Kontrol sesuai `kontrol perangkat.png` (430x921; area konten 412 px,
/// 18 px sisanya strip putih pada ekspor PNG).
///
/// Kejujuran status: tabel `devices` tidak menyimpan status aktuator dan ESP32
/// belum melaporkannya, jadi sakelar hanya mencerminkan perintah terakhir yang
/// DIKIRIM dari aplikasi (POST /devices/{id}/control), bukan konfirmasi relay.
class KontrolTabScreen extends StatefulWidget {
  const KontrolTabScreen({
    super.key,
    this.deviceService,
    this.apiClient,
    this.tokenStore,
    this.onOpenJadwal,
  });

  final DeviceService? deviceService;
  final ApiClient? apiClient;
  final TokenStore? tokenStore;
  final VoidCallback? onOpenJadwal;

  @override
  State<KontrolTabScreen> createState() => _KontrolTabScreenState();
}

class _Actuator {
  const _Actuator(this.name, this.asset, this.behavior, this.command,
      {this.offCommand});
  final String name;
  final String asset;
  final String behavior;
  final String? command; // null: belum ada perintah di API
  final String? offCommand;
}

const _actuators = [
  _Actuator('Pompa Air', 'assets/images/kontrol/act_pompa.png',
      'Menyiram tanaman', 'pompa_on', offCommand: 'pompa_off'),
  _Actuator('Pompa Nutrisi', 'assets/images/kontrol/act_nutrisi.png',
      'Menyalurkan nutrisi', 'nutrisi_on', offCommand: 'nutrisi_off'),
  _Actuator('Grow Light', 'assets/images/kontrol/act_lampu.png',
      'Pencahayaan tanaman', null),
  _Actuator('Kipas', 'assets/images/kontrol/act_kipas.png', 'Sirkulasi udara',
      null),
];

class _KontrolTabScreenState extends State<KontrolTabScreen> {
  late final DeviceService _devices = widget.deviceService ?? DeviceService();
  late final ApiClient _api = widget.apiClient ?? ApiClient();
  late final TokenStore _store = widget.tokenStore ?? SecureTokenStore();

  List<Device> _list = const [];
  bool _loading = true;
  String? _error;
  final Map<String, String> _lastCommand = {};
  String? _busy;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _devices.list();
      if (!mounted) return;
      setState(() {
        _list = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat perangkat. Periksa koneksi server.';
        _loading = false;
      });
    }
  }

  /// Mematikan pompa wajib lewat konfirmasi (desain
  /// `peringatan mati pompa iar.png`); menyalakan langsung dikirim.
  Future<void> _ubahPompa(_Actuator actuator, bool on) async {
    if (!on && !await showPumpOffDialog(context)) return;
    if (!mounted) return;
    await _sendPompa(actuator, on);
  }

  Future<void> _sendPompa(_Actuator actuator, bool on) async {
    final device = _list.isEmpty ? null : _list.first;
    if (device == null) return;
    final command = on ? actuator.command : actuator.offCommand;
    if (command == null) return;
    setState(() => _busy = actuator.name);
    try {
      await _api.post(
        '/devices/${device.id}/control',
        body: {'command': command},
        token: await _store.read(),
      );
      if (!mounted) return;
      setState(() => _lastCommand[actuator.name] = command);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Perintah $command dikirim. '
            'Menunggu konfirmasi perangkat — relay belum tentu berubah.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Perintah gagal dikirim: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  void _explain(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$what belum didukung backend dan ESP32. '
            'Fitur ini menunggu firmware melaporkan status aktuator.'),
      ),
    );
  }

  String get _bannerTitle {
    if (_loading) return 'Memuat perangkat…';
    if (_error != null) return 'Server tidak terjangkau';
    if (_list.isEmpty) return 'Belum ada perangkat terhubung';
    final online = _list.where((d) => d.status == 'online').length;
    return online == _list.length
        ? 'Semua perangkat terhubung'
        : '$online dari ${_list.length} perangkat terhubung';
  }

  String get _bannerSub {
    if (_loading) return 'Menghubungi server SmartHydro';
    if (_error != null) return 'Tarik lagi atau periksa jaringan';
    if (_list.isEmpty) return 'Hubungkan perangkat lebih dulu';
    final last = _list.first.lastSeen;
    return last == null
        ? 'Belum ada laporan koneksi dari perangkat'
        : 'Koneksi terakhir ${relativeTime(last)}';
  }

  @override
  Widget build(BuildContext context) {
    final online = _list.where((d) => d.status == 'online').length;

    return ColoredBox(
      color: DColor.bg,
      child: DesignCanvas(
        height: 837,
        children: [
          const DText('Kontrol Perangkat',
              x: 33, y: 62, size: 18, weight: FontWeight.w700),
          const DText('Kelola perangkat kebunmu',
              x: 33, y: 84, size: 11, color: DColor.inkSoft),

          // Banner status
          const DBox(
            x: 33,
            y: 108,
            width: 346,
            height: 47,
            color: DColor.banner,
            radius: 14,
          ),
          Positioned(
            left: 48,
            top: 124,
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: Color(0xFF20A46F),
                shape: BoxShape.circle,
              ),
            ),
          ),
          DText(_bannerTitle,
              x: 69, y: 121, size: 11.5, color: DColor.greenMuted),
          DText(_bannerSub,
              x: 69, y: 136, size: 10, color: DColor.greenPale),
          if (!_loading && _error == null && _list.isNotEmpty)
            DText('$online/${_list.length} Online',
                x: 302,
                y: 126,
                width: 66,
                align: TextAlign.right,
                size: 10,
                color: const Color(0xFF478564)),

          // Mode pengoperasian: tidak disimpan backend, radio tanpa pilihan.
          const DText('Mode Pengoperasian',
              x: 33, y: 176, size: 12, weight: FontWeight.w600,
              color: Color(0xFF203D31)),
          const DBox(x: 33, y: 198, width: 348, height: 48, radius: 14,
              color: Color(0xFFE9EDE8)),
          const DBox(x: 37, y: 202, width: 169, height: 40, radius: 12),
          const Positioned(
            left: 70, top: 213,
            child: Icon(Icons.schedule, size: 18, color: DColor.greenText),
          ),
          DText('Otomatis',
              x: 101, y: 218, size: 12, weight: FontWeight.w600,
              color: DColor.greenText),
          const Positioned(
            left: 239, top: 214,
            child: Icon(Icons.tune, size: 17, color: Color(0xFF7E8C83)),
          ),
          DText('Manual', x: 288, y: 218, size: 12, color: Color(0xFF7E8C83)),
          Positioned(
            left: 37,
            top: 202,
            width: 169,
            height: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _explain('Mode pengoperasian'),
            ),
          ),
          Positioned(
            left: 230,
            top: 202,
            width: 120,
            height: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _explain('Mode pengoperasian'),
            ),
          ),

          // Daftar aktuator
          const DText('Perangkat Saya',
              x: 33, y: 256, size: 12, weight: FontWeight.w600,
              color: Color(0xFF203D31)),
          DText(_list.isEmpty ? 'Belum ada' : '${_list.length} perangkat',
              x: 300,
              y: 256,
              width: 82,
              align: TextAlign.right,
              size: 10,
              color: DColor.body),

          if (_list.isEmpty && !_loading)
            const DEmptyRow(
              x: 33,
              y: 279,
              width: 350,
              height: 112,
              title: 'Belum ada perangkat',
              body: 'Hubungkan perangkat SmartHydro melalui Pengaturan awal '
                  'agar kontrol pompa dapat dipakai.',
            )
          else
            for (var i = 0; i < _actuators.length; i++)
              ..._card(_actuators[i], 279 + i * 124),

          // Catatan kejujuran state aktuator
          if (_list.isNotEmpty)
            const DText(
              'Sakelar = perintah terakhir dari aplikasi, bukan konfirmasi relay.',
              x: 33,
              y: 800,
              width: 350,
              size: 9.5,
              color: DColor.inkSoft,
            ),
        ],
      ),
    );
  }

  List<Widget> _card(_Actuator a, double y) {
    final supported = a.command != null && _list.isNotEmpty;
    final sent = _lastCommand[a.name];
    final status = sent == null
        ? (supported ? 'Belum dilaporkan' : 'Belum didukung')
        : 'Menunggu konfirmasi perangkat';
    return [
      DBox(x: 33, y: y, width: 350, height: 112),
      DIconBox(x: 47, y: y + 16, asset: a.asset),
      DText(a.name,
          x: 107, y: y + 14, size: 14, weight: FontWeight.w600,
          color: DColor.cardTitle),
      Positioned(
        left: 107,
        top: y + 40,
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            // Abu-abu: perintah hanya terkirim, belum dikonfirmasi perangkat.
            color: DColor.inkSoft,
            shape: BoxShape.circle,
          ),
        ),
      ),
      DText('$status · ${a.behavior}',
          x: 119, y: y + 37, width: 206, size: 10.5, color: DColor.body),
      DSwitch(
        x: 323,
        y: y + 26,
        value: sent == a.command,
        onChanged: supported && _busy == null ? (v) => _ubahPompa(a, v) : null,
      ),
      DText('Atur Jadwal',
          x: 64, y: y + 73, size: 11.5, color: DColor.greenLink,
          weight: FontWeight.w500),
      Positioned(
        left: 352,
        top: y + 70,
        child: const Icon(Icons.chevron_right, size: 16, color: DColor.greenLink),
      ),
      Positioned(
        left: 33,
        top: y + 64,
        width: 350,
        height: 40,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onOpenJadwal?.call(),
        ),
      ),
    ];
  }
}
