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
    // Kartu FAQ putih x20..370; item terbuka 86 px, item tertutup 46 px.
    const faqTop = 512.0;
    final faqItems = <Widget>[];
    var faqY = faqTop;
    for (var i = 0; i < _faq.length; i++) {
      final terbuka = _faqTerbuka == i;
      final tinggi = terbuka ? 86.0 : 46.0;
      faqItems.addAll([
        if (terbuka)
          DBox(x: 20, y: faqY, width: 350, height: tinggi, radius: 16,
              color: const Color(0xFFF1F8F3)),
        if (!terbuka && i > 0)
          DBox(x: 32, y: faqY, width: 326, height: 1, radius: 0,
              color: const Color(0xFFEDF0EB)),
        DText(_faq[i].$1,
            x: 37, y: faqY + 16, width: 280,
            size: terbuka ? 12.5 : 11.5,
            weight: FontWeight.w600,
            color: terbuka ? const Color(0xFF14532D) : DColor.inkDeep),
        Positioned(
          left: 336, top: faqY + (terbuka ? 14 : 14),
          child: Icon(terbuka ? Icons.expand_less : Icons.expand_more,
              size: 16, color: terbuka ? const Color(0xFF16865F) : DColor.muted),
        ),
        if (terbuka)
          DText(_faq[i].$2,
              x: 37, y: faqY + 40, width: 310, size: 10, maxLines: 3,
              lineHeight: 1.5, color: DColor.body),
        Positioned(
          left: 20, top: faqY, width: 350,
          height: tinggi,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _faqTerbuka = i),
          ),
        ),
      ]);
      faqY += tinggi;
    }
    final faqTotal = faqY - faqTop;
    final footerY = faqTop + faqTotal + 22 > 712 ? faqTop + faqTotal + 22 : 712.0;

    return Scaffold(
      // Desain 54 berlatar krem #F3F1EA, bukan putih.
      backgroundColor: const Color(0xFFF3F1EA),
      body: ColoredBox(
      color: const Color(0xFFF3F1EA),
      child: DesignCanvas(
        width: 390,
        height: math.max(844.0, footerY + 112),
        children: [
          DBack(
            x: 26,
            y: 58,
            bgColor: Colors.white,
            bgRadius: 11,
            bgSize: 40,
          ),
          const DText('Panduan & Bantuan',
              x: 110, y: 63, width: 220, size: 19, weight: FontWeight.w700),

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

          // Artikel unggulan x20..369 y212..330, gradasi hijau.
          const Positioned(
            left: 20, top: 212, width: 349, height: 118,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E9C62), Color(0xFF16663A)],
                ),
              ),
            ),
          ),
          const DBox(
            x: 36, y: 226, width: 96, height: 20, radius: 10,
            color: Color(0x33FFFFFF),
          ),
          const DText('ARTIKEL PILIHAN',
              x: 36, y: 231, width: 96, size: 8, align: TextAlign.center,
              letterSpacing: 0.6, weight: FontWeight.w700,
              color: Colors.white),
          const DText('Panduan Lengkap Hidroponik\nuntuk Pemula',
              x: 36, y: 254, width: 240, size: 15, maxLines: 2,
              lineHeight: 1.35, weight: FontWeight.w700,
              color: Colors.white),
          const DText('5 menit baca',
              x: 36, y: 303, size: 9.5, color: Color(0xFFCDEBDC)),
          const DBox(
            x: 282, y: 290, width: 78, height: 30, radius: 15,
            color: Colors.white,
          ),
          const DText('Baca →',
              x: 282, y: 300, width: 78, align: TextAlign.center, size: 10.5,
              weight: FontWeight.w700, color: Color(0xFF166B3F)),

          const DText('TIPS BUDIDAYA',
              x: 24, y: 348, size: 9, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),
          const DText('Lihat semua',
              x: 295, y: 349, width: 80, align: TextAlign.right, size: 9.5,
              color: DColor.greenLink),

          // Dua kartu tips x20..190 dan x200..370, y370..474.
          const DBox(x: 20, y: 370, width: 170, height: 104, radius: 16,
              color: Color(0xFFDCEFE3)),
          const DBox(
            x: 35, y: 384, width: 32, height: 32, radius: 10,
            color: Colors.white,
          ),
          const Positioned(
            left: 43, top: 391,
            child: Icon(Icons.eco_outlined, size: 17, color: Color(0xFF1E9E64)),
          ),
          const DText('Mengatur pH Nutrisi',
              x: 35, y: 432, width: 150, size: 10.5, weight: FontWeight.w700,
              color: Color(0xFF14532D)),
          const DText('3 menit baca',
              x: 35, y: 452, size: 9, color: Color(0xFF5C846D)),

          const DBox(x: 200, y: 370, width: 170, height: 104, radius: 16,
              color: Color(0xFFFFF3DF)),
          const DBox(
            x: 215, y: 384, width: 32, height: 32, radius: 10,
            color: Colors.white,
          ),
          const Positioned(
            left: 223, top: 391,
            child: Icon(Icons.schedule, size: 17, color: Color(0xFFE39A1B)),
          ),
          const DText('Jadwal Ganti Larutan',
              x: 215, y: 432, width: 150, size: 10.5, weight: FontWeight.w700,
              color: Color(0xFF5A3D0B)),
          const DText('4 menit baca',
              x: 215, y: 452, size: 9, color: Color(0xFFA6844B)),

          const DText('PERTANYAAN UMUM (FAQ)',
              x: 25, y: 490, size: 9, letterSpacing: 0.6,
              weight: FontWeight.w600, color: DColor.label),

          // Kartu FAQ putih tempat semua item duduk.
          DBox(x: 20, y: faqTop, width: 350,
              height: faqY - faqTop, radius: 16),

          ...faqItems,

          // Kartu bantuan x20..369, didorong turun bila FAQ terbuka.
          DBox(x: 20, y: footerY, width: 349, height: 102, radius: 16,
              borderColor: const Color(0xFFE4E8E1)),
          DText('Masih butuh bantuan?',
              x: 37, y: footerY + 13, size: 13.5, weight: FontWeight.w700,
              color: DColor.inkDeep),
          DText('Tim kami siap membantu, 08.00 - 17.00 WIB.',
              x: 37, y: footerY + 33, width: 300, size: 10, color: DColor.muted),
          Positioned(
            left: 37,
            top: footerY + 54,
            width: 152,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _kontak('WhatsApp'),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline,
                        size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text('WhatsApp',
                        style: TextStyle(
                            fontSize: 11,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 211,
            top: footerY + 54,
            width: 145,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _kontak('Email'),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: DColor.green, width: 1.2),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mail_outline, size: 14, color: DColor.green),
                    SizedBox(width: 6),
                    Text('Email',
                        style: TextStyle(
                            fontSize: 11,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            color: DColor.green)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
