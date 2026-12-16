import 'package:flutter/material.dart';

/// Dialog konfirmasi dari `peringatan mati pompa iar.png` (panel 328x211).
///
/// Diresponsif: lebar dialog menyesuaikan viewport, tidak overflow pada 320 dp.
/// Maksimal 85% lebar viewport untuk mengakhiri overflow di layar semprit.
Future<bool> showPumpOffDialog(BuildContext context) async {
  final hasil = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x99000000),
    builder: (_) => const PumpOffDialogPanel(),
  );
  return hasil ?? false;
}

class PumpOffDialogPanel extends StatelessWidget {
  const PumpOffDialogPanel({super.key});

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        maxHeight: 400,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 211,
        child: Stack(
          children: [
            // Title: 'Matikan Pompa Air?'
            Positioned(
              left: 20,
              top: 60,
              width: 288,
              child: Text(
                'Matikan Pompa Air?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF203D31),
                ),
              ),
            ),
            // Deskripsi: 'Pompa air akan berhenti bekerja. Pastikan tanaman tidak sedang membutuhkan penyiraman sebelum melanjutkan.'
            Positioned(
              left: 20,
              top: 84,
              width: 288,
              child: Text(
                'Pompa air akan berhenti bekerja.\nPastikan tanaman tidak sedang membutuhkan penyiraman sebelum melanjutkan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.5,
                  color: Color(0xFF718178),
                ),
              ),
            ),
            // Batal: pil abu-abu
            Positioned(
              left: 21,
              top: 171,
              width: 136,
              height: 26,
              child: Material(
                color: const Color(0xFFF0F3EF),
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => Navigator.pop(context, false),
                  child: Center(
                    child: Text(
                      'Batal',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF203D31),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Ya, Matikan: pil merah
            Positioned(
              left: 170,
              top: 171,
              width: 136,
              height: 26,
              child: Material(
                color: const Color(0xFFD65E50),
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => Navigator.pop(context, true),
                  child: Center(
                    child: Text(
                      'Ya, Matikan',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pratinjau galeri: panel dialog di atas latar gelap, tanpa membuka dialog.
class PumpOffDialogPreview extends StatelessWidget {
  const PumpOffDialogPreview({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0x99000000),
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: PumpOffDialogPanel(),
      ),
    ),
  );
}
