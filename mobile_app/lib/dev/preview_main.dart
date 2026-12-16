// Entry khusus tangkapan layar (bukan alur produksi): membuka satu layar
// perangkat tanpa login maupun backend.
//
//   flutter run -t lib/dev/preview_main.dart --dart-define=SCREEN=hapus
//   flutter run -t lib/dev/preview_main.dart --dart-define=SCREEN=ganti
//
// Perangkat contoh = isi PNG resmi 25/26 (SmartHydro Kebun, ID 0).
import 'package:flutter/material.dart';

import '../models/device.dart';
import '../screens/devices/ganti_nama_perangkat_screen.dart';
import '../screens/devices/hapus_perangkat_screen.dart';
import '../theme/app_theme.dart';

const _device = Device(id: 0, name: 'SmartHydro Kebun', status: 'online');

void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'hapus');
  runApp(MaterialApp(
    theme: AppTheme.data,
    debugShowCheckedModeBanner: false,
    home: screen == 'ganti'
        ? const GantiNamaPerangkatScreen(device: _device)
        : const HapusPerangkatScreen(device: _device),
  ));
}
