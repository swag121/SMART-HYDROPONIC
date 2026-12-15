// Memuat font Urbanist untuk SEMUA widget test.
//
// Tanpa ini Flutter memakai font uji (setiap glyph selebar font-size), sehingga
// lebar teks tidak mencerminkan perangkat dan tes overflow memberi hasil palsu.
// Catatan: angka posisi di tes tetap memakai satuan desain 412 px.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('Urbanist');
  for (final bobot in const [400, 500, 600, 700]) {
    final berkas = File('assets/fonts/Urbanist-$bobot.ttf');
    if (!berkas.existsSync()) continue;
    final bytes = berkas.readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
  await testMain();
}
