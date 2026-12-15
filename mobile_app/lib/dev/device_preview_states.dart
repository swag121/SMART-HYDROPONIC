import '../models/device.dart';
import '../services/device_service.dart';

/// Daftar perangkat untuk pratinjau desain (galeri UI Preview). Nilainya
/// mengikuti nama pada PNG resmi supaya tata letak bisa dibandingkan; tidak
/// dipakai di alur aplikasi sebenarnya.
class PreviewDevices extends DeviceService {
  PreviewDevices({this.onlyFirst = false});

  /// `menejemen perangkat-1.png`: keadaan setelah satu perangkat dihapus.
  final bool onlyFirst;

  @override
  Future<List<Device>> list() async => [
        const Device(
          id: 1826,
          name: 'SmartHydro Kebun',
          status: 'online',
          lastSeen: null,
          ipAddress: '192.168.1.20',
        ),
        if (!onlyFirst)
          const Device(
            id: 2948,
            name: 'SmartHydro Bibit',
            type: 'bibit',
            status: 'offline',
          ),
      ];
}
