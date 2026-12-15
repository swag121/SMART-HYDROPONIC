import 'dart:async';

import 'package:flutter/widgets.dart';

import '../models/device.dart';
import '../models/sensor_data.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../services/api_client.dart';
import '../services/device_service.dart';
import '../services/sensor_service.dart';

/// Pembungkus khusus galeri UI Preview: memaksa satu keadaan Beranda tanpa
/// menyentuh jaringan dan tanpa mengarang nilai sensor.
///
/// Bukan dipakai di jalur produksi.
class _FixedDevices extends DeviceService {
  _FixedDevices(this._rows);

  final List<Device> _rows;

  @override
  Future<List<Device>> list() async => _rows;
}

class _FixedSensor extends SensorService {
  @override
  Future<SensorData?> getLatestReading({int? deviceId}) async => null;
}

class _OfflineDevices extends DeviceService {
  @override
  Future<List<Device>> list() async =>
      const [Device(id: 1, name: 'Kebun Mary', status: 'offline')];
}

class _NoConnectionDevices extends DeviceService {
  @override
  Future<List<Device>> list() async =>
      throw ApiException('Tidak dapat terhubung ke server');
}

/// `Beranda · Kebun Mary.png` — server menjawab galat (bukan koneksi putus).
class _SyncFailDevices extends DeviceService {
  @override
  Future<List<Device>> list() async =>
      throw ApiException('Server menolak permintaan', 503);
}

/// `beranda 2.png` — pemuatan yang belum selesai (kerangka skeleton).
class _LoadingDevices extends DeviceService {
  @override
  Future<List<Device>> list() => Completer<List<Device>>().future;
}

/// `Beranda · Kebun Mary.png` — gagal sinkron dengan kode HTTP nyata.
Widget syncFailedDashboardPreview() => DashboardScreen(
      deviceService: _SyncFailDevices(),
      sensorService: _FixedSensor(),
    );

/// `beranda 2.png` — keadaan memuat.
Widget loadingDashboardPreview() => DashboardScreen(
      deviceService: _LoadingDevices(),
      sensorService: _FixedSensor(),
    );

/// `Beranda · Kebun Mary-1.png` — perangkat terdaftar tapi offline.
Widget offlineDashboardPreview() => DashboardScreen(
      deviceService: _OfflineDevices(),
      sensorService: _FixedSensor(),
    );

/// `Beranda · Kebun Mary-2.png` — tidak ada respons HTTP sama sekali.
Widget noInternetDashboardPreview() => DashboardScreen(
      deviceService: _NoConnectionDevices(),
      sensorService: _FixedSensor(),
    );

/// `kebun marry.png` — perangkat online dengan nilai dari server (kosong di
/// pratinjau: layar akan memuat data sungguhan saat aplikasi berjalan).
Widget onlineDashboardPreview() => DashboardScreen(
      // Nama untuk sapaan desain "Selamat pagi, Mary".
      userName: 'Mary',
      deviceService: _FixedDevices(const [
        Device(id: 1, name: 'Kebun Mary', status: 'online'),
      ]),
      sensorService: _FixedSensor(),
    );
