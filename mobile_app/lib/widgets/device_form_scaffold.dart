import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design_kit.dart';

/// Kerangka dua layar formulir perangkat (`ganti nama perangkat.png` — 25 dan
/// `hapus perangkat.png` — 26). Geometri diambil dari PNG 412 px: header tinta
/// y64, kartu selebar 364 px mulai x24, tombol y817 setinggi 48, tautan batal
/// di bawahnya.
///
/// Berbeda dari [DesignCanvas] (kanvas absolut 412 px yang menskalakan seluruh
/// isi, termasuk huruf), layar ini memakai Column: ukuran huruf tetap sesuai
/// desain di semua lebar dan tinggi isi bertambah bila teks membungkus.
class DeviceFormScaffold extends StatelessWidget {
  const DeviceFormScaffold({
    super.key,
    required this.title,
    required this.children,
    this.primaryLabel,
    this.onPrimary,
    this.cancelLabel,
    this.onCancel,
    required this.footerGap,
    this.primaryColor,
    this.linkColor,
    this.footerNote,
    this.linkFontSize = 13,
  });

  final String title;
  final List<Widget> children;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? cancelLabel;
  final VoidCallback? onCancel;

  /// Warna tautan kaki (26 hapus perangkat: `DColor.danger`).
  final Color? linkColor;

  /// Catatan kecil di bawah tautan (24/27: keterangan pemakaian).
  final String? footerNote;

  /// 26/25 memakai 13 px; 24 (Detail Perangkat) 15 px.
  final double linkFontSize;

  /// Jarak PNG antara kartu terakhir dan tombol utama (26: 88, 25: 293).
  final double footerGap;
  final Color? primaryColor;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // PNG sudah memuat status bar setinggi 24 px; kepala layar 33 px di bawahnya.
    final atas = math.max(57.0, media.viewPadding.top + 33);
    // 24 px cadangan navigation bar Android (frame Figma 921 px tidak
    // menyisakannya); di perangkat ber-gestur dipakai padding sistem.
    final bawah = math.max(24.0, media.viewPadding.bottom + 8);
    return Scaffold(
      backgroundColor: DColor.bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom + bawah),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 412),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: atas),
                  _Header(title: title),
                  ...children,
                  SizedBox(height: footerGap),
                  if (primaryLabel != null)
                    _PrimaryButton(
                      label: primaryLabel!,
                      color: primaryColor ?? DColor.green,
                      onPressed: onPrimary,
                    ),
                  if (primaryLabel != null && cancelLabel != null)
                    const SizedBox(height: 18),
                  if (cancelLabel != null)
                    _CancelLink(
                      label: cancelLabel!,
                      onTap: onCancel,
                      color: linkColor,
                      fontSize: linkFontSize,
                    ),
                  if (footerNote != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      footerNote!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: DColor.inkSoft,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          // Chevron tinta x41: kotak 28 px mulai x28 = 4 px di dalam margin 24.
          const SizedBox(width: 4),
          SizedBox(
            width: 28,
            height: 28,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: const Center(
                child: Icon(Icons.arrow_back_ios_new, size: 17, color: DColor.ink),
              ),
            ),
          ),
          const SizedBox(width: 21),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 18,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: DColor.ink,
              ),
            ),
          ),
        ],
      );
}

/// Kartu putih (atau berwarna) dengan tinggi minimum dari PNG; tinggi ikut
/// bertambah bila teks membungkus pada layar sempit / skala teks besar.
class DFormCard extends StatelessWidget {
  const DFormCard({
    super.key,
    required this.child,
    this.minHeight = 0,
    this.color = Colors.white,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double minHeight;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final aktif = onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? color : DColor.trackDisabled,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            height: 1,
            fontWeight: FontWeight.w600,
            color: aktif ? Colors.white : DColor.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _CancelLink extends StatelessWidget {
  const _CancelLink({
    required this.label,
    required this.onTap,
    this.color,
    this.fontSize = 13,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 36,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: color == null ? FontWeight.w400 : FontWeight.w600,
                color: color ?? (onTap == null ? DColor.inkSoft : DColor.body),
              ),
            ),
          ),
        ),
      );
}
