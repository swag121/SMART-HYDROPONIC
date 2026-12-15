// Driver untuk audit Tahap 1: menyimpan screenshot yang dikirim test.
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final outDir = Platform.environment['AUDIT_OUT'] ??
      'D:/SMART-HYDROPONIC/visual_check/tahap1_emu';
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
      final dir = Directory(outDir);
      if (!dir.existsSync()) dir.createSync(recursive: true);
      File('$outDir/$name.png').writeAsBytesSync(bytes);
      return true;
    },
  );
}
