// Entry khusus tangkapan layar (bukan alur produksi): membuka satu layar
// perangkat tanpa login maupun backend.
//
//   flutter run -t lib/dev/preview_main.dart --dart-define=SCREEN=detail
//   --dart-define=SCREEN=hapus|ganti|detailoff|manajemen|manajemen1
//
// Perangkat contoh = isi PNG resmi (fixture terisolasi, bukan data produksi).
import 'package:flutter/material.dart';

import '../models/device.dart';
import '../screens/devices/detail_perangkat_screen.dart';
import '../screens/devices/ganti_nama_perangkat_screen.dart';
import '../screens/devices/hapus_perangkat_screen.dart';
import '../screens/devices/manajemen_perangkat_screen.dart';
import '../theme/app_theme.dart';
import 'device_preview_states.dart';

const _device = Device(id: 0, name: 'SmartHydro Kebun', status: 'online');

void main() {
  const screen = String.fromEnvironment('SCREEN', defaultValue: 'hapus');
  Widget home;
  switch (screen) {
    case 'ganti':
      home = const GantiNamaPerangkatScreen(device: _device);
    case 'detail':
      home = DetailPerangkatScreen(
        device: Device(
          id: 0,
          name: 'SmartHydro Kebun',
          type: 'kebun',
          status: 'online',
          lastSeen: DateTime.now(),
        ),
      );
    case 'detailoff':
      home = DetailPerangkatScreen(
        device: Device(
          id: 2948,
          name: 'SmartHydro Bibit',
          type: 'bibit',
          status: 'offline',
          lastSeen: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      );
    case 'manajemen':
      home = ManajemenPerangkatScreen(deviceService: PreviewDevices());
    case 'manajemen1':
      home = ManajemenPerangkatScreen(
        deviceService: PreviewDevices(onlyFirst: true),
        initialNotice: 'Perangkat berhasil dihapus',
      );
    default:
      home = const HapusPerangkatScreen(device: _device);
  }
  runApp(MaterialApp(
    theme: AppTheme.data,
    debugShowCheckedModeBanner: false,
    home: home,
  ));
}
