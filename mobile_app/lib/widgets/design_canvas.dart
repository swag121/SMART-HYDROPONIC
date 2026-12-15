import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Kanvas desain resmi: koordinat tetap selebar PNG sumber (default 412),
/// diskalakan utuh ke lebar perangkat. Tinggi>layar digulir sehingga tidak ada
/// overflow. Semua angka x/y/width/height memakai satuan piksel desain apa
/// adanya.
class DesignCanvas extends StatelessWidget {
  const DesignCanvas({
    super.key,
    required this.height,
    required this.children,
    this.width = 412,
  });

  static const double defaultWidth = 412;

  /// Lebar kanvas = lebar isi PNG sumber. Ekspor kebun/tanaman memakai 390 px,
  /// jadi angkanya tidak boleh dibagi 412 saat dipetakan.
  final double width;

  /// Tinggi kanvas desain (917/921 px sesuai PNG sumber).
  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Batas skala: TIDAK memperbesar di atas 1,0. Frame desain 390/413/430 px
    // sebelumnya dinaikkan ke lebar perangkat (mis. 412 px -> 1,056) sehingga
    // semua ukuran huruf ikut membesar 5,6% dan semua y bergeser +16..+33 px.
    // Dengan batas 1,0 huruf tetap seukuran desain dan margin menyamping
    // dibiarkan selebar selisih frame (Center di bawah).
    final scale = math.min(MediaQuery.sizeOf(context).width / width, 1.0);
    // PNG 412x917 sudah memuat status bar (jam 09:30 di y=15) -> TIDAK pakai
    // SafeArea, kalau tidak seluruh isi bergeser setinggi status bar.
    // Padding bawah hanya untuk keyboard supaya field terakhir tetap terjangkau.
    return Material(
      // Layar tanpa Scaffold (9 layar) tetap butuh Material: tanpa itu setiap
      // Text digambar Flutter dengan garis kuning ganda saat debug.
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        // Ruang bawah = keyboard + area sistem (gestur/nav bar). Tanpa
        // viewPadding, tombol di y>890 tertutup navigation bar dan tidak bisa
        // digulir ke atas.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Center(
          child: SizedBox(
            width: width * scale,
            height: height * scale,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(children: children),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu elemen pada kanvas desain (satuan px desain).
class DesignAt extends StatelessWidget {
  const DesignAt({
    super.key,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.child,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y,
        width: width,
        height: height,
        child: child,
      );
}
