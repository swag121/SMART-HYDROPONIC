import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// Tiga desain `Pengaturan awal`: Hubungkan perangkat (1 dari 3),
/// Sambungkan Wi-Fi (2 dari 3), Kebun siap (3 dari 3).
///
/// Yang nyata: sapaan memakai nama akun dari `GET /auth/me`; langkah 1→2 hanya
/// navigasi lokal. Pemindaian Wi-Fi dan provisioning ada di perangkat/endpoint
/// yang belum dibuat, jadi daftar jaringan, kata sandi, dan tombol
/// "Sambungkan"/"Mulai berkebun" dinonaktifkan — tidak ada SSID atau
/// keberhasilan karangan.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.initialStep = OnboardingStep.hubungkan,
    this.auth,
    this.connectedSsid,
  });

  final OnboardingStep initialStep;
  final AuthService? auth;

  /// Hanya terisi bila perangkat benar-benar terhubung (jalur belum ada).
  final String? connectedSsid;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum OnboardingStep { hubungkan, wifi, siap }

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final AuthService _auth = widget.auth ?? AuthService();
  late OnboardingStep _step = widget.initialStep;
  String? _name;

  @override
  void initState() {
    super.initState();
    _auth
        .restoreSession()
        .then((session) {
          final name = session?.name.trim();
          if (mounted && name != null && name.isNotEmpty) {
            setState(() => _name = name.split(' ').first);
          }
        })
        .catchError((Object _) {});
  }

  void _go(OnboardingStep step) => setState(() => _step = step);

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: DColor.bg,
        child: DesignCanvas(
          height: 921,
          children: switch (_step) {
            OnboardingStep.hubungkan => _hubungkan(),
            OnboardingStep.wifi => _wifi(),
            OnboardingStep.siap => _siap(),
          },
        ),
      );

  List<Widget> _hubungkan() => [
        const DText('PENGATURAN AWAL',
            x: 43, y: 58, size: 9.5, color: DColor.muted, letterSpacing: 1.2),
        const DText('Hubungkan perangkat',
            x: 43, y: 103, size: 21, weight: FontWeight.w700),
        const DText('1 dari 3',
            x: 290,
            y: 58,
            width: 90,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.right),
        DesignAt(
          x: 140,
          y: 143,
          width: 140,
          height: 191,
          child: Image.asset(
            'assets/images/onboarding/onboarding_plant.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
        DText(_name == null ? 'Halo!' : 'Halo, $_name!',
            x: 0,
            y: 338,
            width: 412,
            size: 21,
            weight: FontWeight.w700,
            align: TextAlign.center),
        const DText('Kebun pintarmu',
            x: 0,
            y: 376,
            width: 412,
            size: 20,
            weight: FontWeight.w700,
            align: TextAlign.center),
        const DText('dimulai di sini',
            x: 0,
            y: 410,
            width: 412,
            size: 20,
            weight: FontWeight.w700,
            align: TextAlign.center),
        const DText(
            'Hubungkan perangkat SmartHydro untuk memantau dan merawat tanaman pertamamu.',
            x: 48,
            y: 459,
            width: 316,
            size: 11.5,
            color: DColor.body,
            maxLines: 2,
            lineHeight: 1.5,
            align: TextAlign.center),
        const DText('Sebelum mulai',
            x: 40, y: 543, size: 10, color: DColor.muted, letterSpacing: 0.4),
        DBox(x: 24, y: 520, width: 364, height: 204, radius: 18),
        const _StepRow(
            number: 1,
            y: 579,
            title: 'Nyalakan perangkat',
            detail: 'Pastikan lampu indikator menyala.'),
        const _StepRow(
            number: 2,
            y: 627,
            title: 'Siapkan Wi-Fi 2,4 GHz',
            detail: 'Siapkan nama dan kata sandi jaringan.'),
        const _StepRow(
            number: 3,
            y: 674,
            title: 'Dekatkan ponsel',
            detail: 'Tetap berada di dekat perangkat.'),
        DButton(
            x: 32,
            y: 762,
            width: 348,
            height: 45,
            label: 'Hubungkan perangkat',
            onPressed: () => _go(OnboardingStep.wifi)),
        _TextLink(
            label: 'Nanti saja',
            y: 833,
            onTap: () => Navigator.maybePop(context)),
        const DText('Perangkat bisa ditambahkan kapan saja.',
            x: 0,
            y: 866,
            width: 412,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.center),
      ];

  List<Widget> _wifi() => [
        const DText('PENGATURAN AWAL',
            x: 43, y: 58, size: 9.5, color: DColor.muted, letterSpacing: 1.2),
        const DText('Sambungkan ke Wi-Fi',
            x: 32, y: 103, size: 15, weight: FontWeight.w600),
        const DText('Sambungkan',
            x: 43, y: 160, size: 21, weight: FontWeight.w700),
        const DText('ke Wi-Fi',
            x: 43, y: 194, size: 21, weight: FontWeight.w700),
        const DText('2 dari 3',
            x: 290,
            y: 58,
            width: 90,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.right),
        const DText(
            'Pilih jaringan rumahmu agar SmartHydro tetap terhubung dan siap merawat tanaman.',
            x: 42,
            y: 244,
            width: 330,
            size: 11.5,
            color: DColor.body,
            maxLines: 2,
            lineHeight: 1.5),
        const DText('Jaringan tersedia',
            x: 42, y: 321, size: 10, color: DColor.muted, letterSpacing: 0.4),
        const DText('Pindai ulang',
            x: 262,
            y: 321,
            width: 110,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.right),
        DBox(x: 24, y: 354, width: 364, height: 207, radius: 16),
        const Positioned(
            left: 42,
            top: 380,
            child: Icon(Icons.wifi_find, size: 24, color: DColor.muted)),
        const DText('Daftar jaringan belum tersedia',
            x: 76, y: 382, width: 292, size: 12.5, weight: FontWeight.w600),
        const DText(
            'Pemindaian dilakukan perangkat. Endpoint provisioning Wi-Fi belum ada, jadi tidak ada jaringan yang bisa dipilih.',
            x: 40,
            y: 412,
            width: 330,
            size: 9.5,
            color: DColor.muted,
            maxLines: 3,
            lineHeight: 1.45),
        const DText('Kata sandi Wi-Fi',
            x: 42, y: 592, size: 10, color: DColor.muted, letterSpacing: 0.4),
        DBox(x: 24, y: 609, width: 364, height: 49, radius: 14),
        const DText('Pilih jaringan dulu',
            x: 42, y: 625, width: 320, size: 12, color: DColor.muted),
        // Tip perangkat keras dari PNG (bukan data), aman ditampilkan tetap.
        DBox(x: 24, y: 691, width: 364, height: 47, radius: 14),
        const Positioned(
            left: 42,
            top: 698,
            child: Icon(Icons.lightbulb_outline, size: 16, color: DColor.muted)),
        const DText('Gunakan Wi-Fi 2,4 GHz',
            x: 76, y: 700, width: 300, size: 10.5, weight: FontWeight.w600),
        const DText('Jaringan 5 GHz belum didukung',
            x: 76, y: 717, width: 300, size: 9.5, color: DColor.muted),
        DButton(x: 32, y: 762, width: 348, height: 45, label: 'Sambungkan'),
        _TextLink(
            label: 'Kembali',
            y: 831,
            onTap: () => _go(OnboardingStep.hubungkan)),
        const DText('Tetap dekat dengan perangkat saat menghubungkan.',
            x: 0,
            y: 866,
            width: 412,
            size: 9.5,
            color: DColor.muted,
            align: TextAlign.center),
      ];

  List<Widget> _siap() {
    final ssid = widget.connectedSsid;
    final siap = ssid != null;
    return [
      const DText('PENGATURAN AWAL',
          x: 43, y: 58, size: 9.5, color: DColor.muted, letterSpacing: 1.2),
      const DText('Selesaikan pengaturan',
          x: 43, y: 103, size: 21, weight: FontWeight.w700),
      const DText('3 dari 3',
          x: 290,
          y: 58,
          width: 90,
          size: 9.5,
          color: DColor.muted,
          align: TextAlign.right),
      DesignAt(
        x: 140,
        y: 143,
        width: 140,
        height: 191,
        child: Image.asset(
          'assets/images/onboarding/onboarding_plant.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ),
      DText(siap ? 'Berhasil terhubung' : 'Menunggu perangkat terhubung',
          x: 0,
          y: 338,
          width: 412,
          size: 19,
          weight: FontWeight.w700,
          align: TextAlign.center),
      const DText('Kebun pintarmu',
          x: 0,
          y: 376,
          width: 412,
          size: 20,
          weight: FontWeight.w700,
          align: TextAlign.center),
      const DText('siap dirawat!',
          x: 0,
          y: 410,
          width: 412,
          size: 20,
          weight: FontWeight.w700,
          align: TextAlign.center),
      DText(
          siap
              ? 'SmartHydro sudah terhubung ke Wi-Fi. Beri nama kebunmu untuk mulai memantau.'
              : 'Langkah ini selesai setelah perangkat benar-benar terhubung ke Wi-Fi.',
          x: 44,
          y: 452,
          width: 324,
          size: 11.5,
          color: DColor.body,
          maxLines: 2,
          lineHeight: 1.5,
          align: TextAlign.center),
      const DText('Nama kebun',
          x: 42, y: 521, size: 10, color: DColor.muted, letterSpacing: 0.4),
      DBox(x: 24, y: 537, width: 364, height: 52, radius: 14),
      DText(siap ? 'Kebun' : 'Menunggu perangkat',
          x: 42,
          y: 553,
          width: 320,
          size: 12,
          color: siap ? DColor.ink : DColor.muted),
      const DText('Nama ini bisa diubah nanti di pengaturan.',
          x: 0,
          y: 602,
          width: 412,
          size: 9.5,
          color: DColor.muted,
          align: TextAlign.center),
      DBox(x: 24, y: 640, width: 364, height: 96, radius: 18),
      const Positioned(
          left: 44,
          top: 660,
          child: Icon(Icons.router, size: 22, color: DColor.green)),
      const DText('SmartHydro',
          x: 80, y: 660, width: 280, size: 12.5, weight: FontWeight.w600),
      DText(siap ? 'Terhubung ke $ssid' : 'Belum terhubung ke jaringan',
          x: 80, y: 682, width: 280, size: 10, color: DColor.muted),
      DButton(
          x: 32,
          y: 762,
          width: 348,
          height: 45,
          label: 'Mulai berkebun',
          onPressed: siap ? () => Navigator.maybePop(context) : null),
      _TextLink(
          label: 'Kembali', y: 830, onTap: () => _go(OnboardingStep.wifi)),
      const DText('Pantau kondisi dan rawat tanaman dari beranda.',
          x: 0,
          y: 870,
          width: 412,
          size: 9.5,
          color: DColor.muted,
          align: TextAlign.center),
    ];
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.y,
    required this.title,
    required this.detail,
  });

  final int number;
  final double y;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(
          left: 44,
          top: y - 2,
          child: Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Color(0xFFE4EAE0), shape: BoxShape.circle),
            child: Text('$number',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DColor.green)),
          ),
        ),
        DText(title,
            x: 78, y: y, width: 280, size: 12, weight: FontWeight.w600),
        DText(detail,
            x: 78, y: y + 18, width: 280, size: 9.5, color: DColor.muted),
      ]);
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.y, this.onTap});

  final String label;
  final double y;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Positioned(
        left: 0,
        top: y - 4,
        width: 412,
        height: 34,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: DColor.body)),
          ),
        ),
      );
}
