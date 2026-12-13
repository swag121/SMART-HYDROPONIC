import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/harvest.dart';

/// Membuat PDF dari catatan panen nyata lalu membuka lembar bagikan Android.
/// Tidak ada angka contoh: berat yang belum ditimbang ditulis "--".
Future<void> shareHarvestPdf({
  required List<Harvest> rows,
  required DateTime from,
  required DateTime to,
}) async {
  final bytes = await buildHarvestPdf(rows: rows, from: from, to: to);
  await Printing.sharePdf(
    bytes: bytes,
    filename: 'laporan-panen-${DateFormat('yyyyMMdd').format(to)}.pdf',
  );
}

/// Bytes PDF saja, tanpa membuka lembar bagikan (dipakai tes).
Future<Uint8List> buildHarvestPdf({
  required List<Harvest> rows,
  required DateTime from,
  required DateTime to,
}) async {
  final doc = pw.Document();
  final total = rows.map((r) => r.weightKg).whereType<double>().toList();
  final totalKg = total.isEmpty ? null : total.reduce((a, b) => a + b);
  final plants = rows.map((r) => r.plantId).toSet().length;
  final durations =
      rows.map((r) => r.durationDays).whereType<int>().toList();
  final avg = durations.isEmpty
      ? null
      : (durations.reduce((a, b) => a + b) / durations.length).round();
  final fmt = DateFormat('dd/MM/yyyy');
  final sorted = [...rows]..sort((a, b) => b.harvestedAt.compareTo(a.harvestedAt));

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Text('Laporan Panen SmartHydro',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text('${fmt.format(from)} - ${fmt.format(to)}',
            style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 16),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _stat('Total Panen', totalKg == null ? '--' : '${_kg(totalKg)} kg'),
            _stat('Jumlah Tanaman', '$plants'),
            _stat('Rata-rata Durasi', avg == null ? '--' : '$avg hari'),
            _stat('Catatan', '${rows.length}'),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.TableHelper.fromTextArray(
          headers: const ['Tanggal', 'Tanaman', 'Berat', 'Durasi', 'Catatan'],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
            4: pw.Alignment.centerLeft,
          },
          data: [
            for (final h in sorted)
              [
                fmt.format(h.harvestedAt.toLocal()),
                h.plantName,
                h.weightKg == null ? '--' : '${_kg(h.weightKg!)} kg',
                h.durationDays == null ? '--' : '${h.durationDays} hari',
                h.note ?? '',
              ],
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text(
            'Dibuat dari catatan panen yang tersimpan di server. Berat "--" '
            'berarti belum ditimbang.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      ],
    ),
  );

  final bytes = await doc.save();
  return bytes;
}

String _kg(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(2).replaceAll('.', ',');
}

pw.Widget _stat(String label, String value) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
        pw.Text(value,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
      ],
    );
