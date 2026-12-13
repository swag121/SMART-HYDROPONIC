import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/design_canvas.dart';

/// Tab yang desainnya sudah dipetakan tetapi belum diimplementasikan
/// (Kontrol, Jadwal, Statistik). Tidak ada data contoh: hanya keterangan.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: DesignCanvas(
        height: 921 - 84,
        children: [
          DesignAt(
            x: 36,
            y: 79 - 22 * 0.22,
            width: 300,
            height: 32,
            child: Text(title,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingGreen)),
          ),
          DesignAt(
            x: 63,
            y: 400,
            width: 290,
            height: 70,
            child: Text(note,
                maxLines: 3,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, height: 1.45, color: AppColors.emptyBody)),
          ),
        ],
      ),
    );
  }
}
