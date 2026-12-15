import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_design.dart';
import '../../widgets/design_canvas.dart';

/// Verifikasi OTP — tata letak mengikuti `OTP.png` (412x921), 6 kotak.
/// Backend belum punya endpoint OTP (K1 Fase 1): verifikasi tidak dipalsukan.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _notice(String message, {bool error = false}) =>
      showAuthNotice(context, message, error: error);

  void _handleVerify() {
    if (_otpController.text.length < 6) {
      _notice('Masukkan 6 digit kode OTP', error: true);
      return;
    }
    _notice('Verifikasi OTP belum tersedia. Server belum punya endpoint verifikasi.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        height: 921,
        children: [
          const DesignAt(x: 18, y: 42, width: 44, height: 44, child: DesignBackButton()),
          // Maskot = crop 1:1 dari `OTP.png` bbox (99,105) 226x222.
          const DesignAt(
            x: 99,
            y: 105,
            width: 226,
            height: 222,
            child: Image(
              image: AssetImage('assets/images/auth/otp_mascot.png'),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const DesignAt(
            x: 40,
            y: 352,
            width: 332,
            height: 32,
            child: Center(
              child: Text(
                'Verifikasi OTP',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w700,
                  color: AppColors.authTitle,
                ),
              ),
            ),
          ),
          // Subjudul PNG: tinta y401-439, 2 baris, 14 px (lebar 245/235).
          // Alamat email contoh di PNG tidak ditampilkan (data karangan).
          const DesignAt(
            x: 76,
            y: 397,
            width: 260,
            height: 44,
            child: Text(
              'silakan masukan kode OTP yang telah dikirimkan ke email Anda',
              textAlign: TextAlign.center,
              // Bobot 500: baris 1 PNG 245 px (teks sama), app 400 @14 = 240 px.
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.45, color: AppColors.textSecondary),
            ),
          ),
          DesignAt(
            x: 14,
            y: 474,
            width: 382,
            height: 56,
            child: OtpBoxes(controller: _otpController),
          ),
          DesignAt(
            x: 125,
            y: 560,
            width: 148,
            height: 20,
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => _notice('Pengiriman ulang kode belum tersedia di server.'),
                child: Text(
                  'kirim ulang (00.30)',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          DesignAt(
            x: 32,
            y: 606,
            width: 348,
            height: 46,
            child: DesignButton(
              label: 'Verifikasi',
              fontSize: 15,
              radius: 22,
              onPressed: _handleVerify,
            ),
          ),
          const DesignAt(
            x: 20,
            y: 668,
            width: 372,
            height: 44,
            child: BackendNotice(
              text: 'Belum tersedia di server: belum ada endpoint pengiriman maupun verifikasi OTP.',
            ),
          ),
        ],
      ),
    );
  }
}
