import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/design_canvas.dart';
import '../../widgets/design_kit.dart';

/// `panduan & bantuan.png` (390x844). Konten bantuan statis dari desain resmi;
/// tidak ada API yang dibutuhkan dan tidak ada tautan palsu — tombol WhatsApp
/// dan Email hanya membuka penjelasan kontak yang belum dikonfigurasi.
class PanduanBantuanScreen extends StatefulWidget {
  const PanduanBantuanScreen({super.key});

  @override
  State<PanduanBantuanScreen> createState() => _PanduanBantuanScreenState();
}

class _PanduanBantuanScreenState extends State<PanduanBantuanScreen> {
  static const _topics = ['Semua', 'Nutrisi', 'Hama', 'Perangkat', 'Panen'];
  int _topic = 0;

  final _cari = TextEditingController();
  int _faqTerbuka = 0;

  static const _faq = [
    (
      'Bagaimana cara menambah perangkat?',
      'Buka Manajemen Perangkat, pilih "Tambah Perangkat", lalu ikuti langkah '
          'koneksi Wi-Fi.',
    ),
    (
      'Kenapa sensor tidak akurat?',
      'Sensor perlu dikalibrasi. Buka Pengaturan Sensor untuk melihat nilai '
          'kalibrasi yang dipakai perangkat.',
    ),
    (
      'Bagaimana cara reset perangkat?',
      'Tekan tombol reset pada perangkat selama 5 detik sampai LED berkedip, '
          'lalu hubungkan ulang dari aplikasi.',
    ),
  ];

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _kontak(String kanal) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kontak $kanal belum dikonfigurasi di aplikasi ini. '
            'Belum ada nomor/alamat resmi yang bisa dibuka.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var faqY = 512.0;
    final faqItems = <Widget>[];
    for (var i = 0; i < _faq.length; i++) {
      final terbuka = _faqTerbuka == i;
      faqItems.addAll([
        DBox(x: 20, y: faqY, width: 349, height: terbuka ? 90 : 26, radius: 0,
            color: const Color(0xFFF7F8F4)),
        DText(_faq[i].$1,
            x: 37, y: faqY + 8, width: 290, size: 10.5,
            weight: FontWeight.w600, color: DColor.inkDeep),
        Positioned(
          left: 340, top: faqY + 9,
          child: Icon(terbuka ? Icons.expand_less : Icons.expand_more,
              size: 15, color: DColor.muted),
        ),
        if (terbuka)
          DText(_faq[i].$2,
              x: 37, y: faqY + 28, width: 300, size: 9.5, maxLines: 3,
              lineHeight: 1.45, color: DColor.body),
        Positioned(
          left: 20, top: faqY, width: 349,
          height: terbuka ? 90 : 26,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _faqTerbuka = i),
          ),
        ),
      ]);
      faqY += terbuka ? 96 : 34;
    }
    final footerY = faqY + 40 > 712 ? faqY + 12 : 712.0;

    return Scaffold(
      // Desain 54 berlatar krem #F3F1EA, bukan putih.
      backgroundColor: const Color(0xFFF3F1EA),
      body: ColoredBox(
      color: const Color(0xFFF3F1EA),
      child: DesignCanvas(
        width: 390,
        height: math.max(844.0, footerY + 112),
        children: [
          DBack(x: 24, y: 57),
          const DText('Panduan & Bantuan',
              x: 110, y: 63, width: 220, size: 17, weight: FontWeight.w700),

          // Kolom cari terukur x20..369 y108..151.
          const DBox(x: 20, y: 108, width: 349, height: 44, radius: 14,
              color: Color(0xFFF4F5F0)),
          const Positioned(
            left: 36, top: 122,
            child: Icon(Icons.search, size: 16, color: DColor.muted),
          ),
          DField(
            x: 58,
            y: 115,
            width: 300,
            height: 30,
            controller: _cari,
            hint: 'Cari panduan atau pertanyaan…',
          ),

          // Pil topik x32..375 y164..195.
          for (var i = 0; i < _topics.length; i++)
            Positioned(
              left: 32 + i * 69,
              top: 164,
              width: 66,
              height: 32,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _topic = i),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _topic == i ? DColor.green : const Color(0xFFF1F3EE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _topics[i],
                      style: TextStyle(
                        fontSize: 9.5,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: _topic == i ? Colors.white : DColor.body,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          const DText('ARTIKEL PILIHAN',
              x: 46, y: 235, size: 9, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),

          // Artikel unggulan x20..369 y248..332.
          const DBox(x: 20, y: 248, width: 349, height: 84, radius: 16,
              color: DColor.panelSoft),
          const DText('Panduan Lengkap Hidroponik\nuntuk Pemula',
              x: 37, y: 261, width: 220, size: 12, maxLines: 2,
              lineHeight: 1.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          const DText('5 menit baca',
              x: 37, y: 308, size: 9, color: DColor.muted),
          const DText('Baca',
              x: 297, y: 297, width: 56, align: TextAlign.right, size: 10,
              weight: FontWeight.w600, color: DColor.greenText),

          const DText('TIPS BUDIDAYA',
              x: 24, y: 348, size: 9, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          const DText('Lihat semua',
              x: 295, y: 349, width: 80, align: TextAlign.right, size: 9.5,
              color: DColor.greenLink),

          // Dua kartu tips x20..192 dan x198..369, y376..470.
          const DBox(x: 20, y: 376, width: 172, height: 94, radius: 16,
              color: Color(0xFFF4F5F0)),
          const DText('Mengatur pH Nutrisi',
              x: 35, y: 424, width: 145, size: 10.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          const DText('3 menit baca',
              x: 35, y: 445, size: 9, color: DColor.muted),
          const DBox(x: 198, y: 376, width: 172, height: 94, radius: 16,
              color: Color(0xFFF4F5F0)),
          const DText('Jadwal Ganti Larutan',
              x: 214, y: 424, width: 145, size: 10.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          const DText('4 menit baca',
              x: 214, y: 445, size: 9, color: DColor.muted),

          const DText('PERTANYAAN UMUM (FAQ)',
              x: 25, y: 490, size: 9, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),

          ...faqItems,

          // Kartu bantuan x20..369 y712..813, didorong turun bila FAQ terbuka
          // (kalau tidak, tombol kontak tertimpa jawaban FAQ).
          DBox(x: 20, y: footerY, width: 349, height: 102, radius: 16,
              color: DColor.panelSoft),
          DText('Masih butuh bantuan?',
              x: 37, y: footerY + 13, size: 11.5, weight: FontWeight.w600,
              color: DColor.inkDeep),
          DText('Tim kami siap membantu, 08.00 - 11.00',
              x: 37, y: footerY + 35, width: 300, size: 9, color: DColor.muted),
          DButton(
            x: 37, y: footerY + 54, width: 152, height: 32, radius: 16,
            label: 'WhatsApp', fontSize: 10.5, filled: false,
            onPressed: () => _kontak('WhatsApp'),
          ),
          DButton(
            x: 211, y: footerY + 54, width: 145, height: 32, radius: 16,
            label: 'Email', fontSize: 10.5, filled: false,
            onPressed: () => _kontak('Email'),
          ),
        ],
      ),
      ),
    );
  }
}
