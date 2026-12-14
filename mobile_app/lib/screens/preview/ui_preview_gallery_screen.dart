import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../config/preview_mode.dart';
import '../../dev/ui_preview_catalog.dart';
import '../../widgets/design_kit.dart';

/// Galeri pratinjau desain, hanya untuk build debug.
///
/// Membuka widget Flutter asli tiap layar, tanpa gambar desain dan tanpa
/// mengirim perintah ke perangkat.
///
/// Selama galeri terbuka, [PreviewMode] aktif sehingga [ApiClient] menolak
/// semua POST/PUT/DELETE di lapisan jaringan. Layar yang punya tombol tulis
/// tetap bisa dibuka, tetapi tombolnya berakhir pada pesan blokir dari klien,
/// bukan request ke server.
class UiPreviewGalleryScreen extends StatefulWidget {
  const UiPreviewGalleryScreen({super.key})
      : assert(kDebugMode, 'UI Preview hanya boleh dipakai di build debug');

  static const routeName = '/dev/ui-preview';

  @override
  State<UiPreviewGalleryScreen> createState() => _UiPreviewGalleryScreenState();
}

class _UiPreviewGalleryScreenState extends State<UiPreviewGalleryScreen> {
  @override
  void initState() {
    super.initState();
    PreviewMode.enter();
  }

  @override
  void dispose() {
    PreviewMode.exit();
    super.dispose();
  }

  Future<void> _open(BuildContext context, PreviewEntry entry) async {
    final builder = entry.builder;
    if (builder == null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(entry.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Belum diimplementasikan. Desain resminya: ${entry.png}'),
              if (entry.note.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(entry.note,
                    style: const TextStyle(fontSize: 12, color: DColor.body)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => builder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiSelesai = previewCountUi(PreviewStatus.selesai);
    final uiSebagian = previewCountUi(PreviewStatus.sebagian);
    final uiBelum = previewCountUi(PreviewStatus.belum);
    final fnSelesai = previewCountFungsi(PreviewStatus.selesai);
    final fnSebagian = previewCountFungsi(PreviewStatus.sebagian);
    final fnBelum = previewCountFungsi(PreviewStatus.belum);

    return Scaffold(
      backgroundColor: DColor.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back, color: DColor.ink),
                  tooltip: 'Kembali',
                ),
                const Expanded(
                  child: Text(
                    'UI Preview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: DColor.ink,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: DColor.trackDisabled,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'DEBUG',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: DColor.label,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Galeri 55 desain resmi SmartHydro. Membuka layar Flutter asli, '
              'bukan gambar desain.',
              style: TextStyle(fontSize: 12.5, height: 1.5, color: DColor.body),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DColor.banner,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UI: $uiSelesai selesai, $uiSebagian sebagian, $uiBelum belum\n'
                    'Fungsi: $fnSelesai selesai, $fnSebagian sebagian, $fnBelum belum',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DColor.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Layar dibuka tanpa data perangkat. Layar yang butuh sensor '
                    'atau perangkat nyata menampilkan keadaan kosong atau galat, '
                    'bukan nilai contoh. Selama galeri terbuka, POST/PUT/DELETE '
                    'diblokir di lapisan jaringan, jadi tombol Simpan atau '
                    'sakelar tidak bisa mengubah data.',
                    style: TextStyle(
                        fontSize: 11.5, height: 1.45, color: DColor.body),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            for (final group in previewCatalog) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        group.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: DColor.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${group.entries.length}',
                      style: const TextStyle(
                          fontSize: 12, color: DColor.inkSoft),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < group.entries.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF0F0EA),
                          indent: 16,
                          endIndent: 16,
                        ),
                      _EntryRow(
                        entry: group.entries[i],
                        onTap: () => _open(context, group.entries[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.onTap});

  final PreviewEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bisa = entry.builder != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              bisa ? Icons.open_in_new : Icons.lock_outline,
              size: 16,
              color: bisa ? DColor.greenText : DColor.inkSoft,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: bisa ? DColor.cardTitle : DColor.body,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.png,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10.5, color: DColor.inkSoft),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusChip(prefix: 'UI', status: entry.ui),
                const SizedBox(height: 2),
                _StatusChip(prefix: 'Fungsi', status: entry.fungsi),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.prefix, required this.status});

  final String prefix;
  final PreviewStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      PreviewStatus.selesai => ('Selesai', DColor.greenSoft, DColor.greenText),
      PreviewStatus.sebagian => ('Sebagian', DColor.trackDisabled, DColor.label),
      PreviewStatus.belum => ('Belum', DColor.trackDisabled, DColor.inkSoft),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$prefix $label',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
