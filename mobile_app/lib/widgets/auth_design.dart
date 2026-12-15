import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// Gaya bersama layar autentikasi, diukur dari PNG resmi Fase 1:
/// radius kartu input 8, radius tombol 16, radius tombol kembali 9.

InputDecoration designInputDecoration({
  required String hint,
  Color fill = AppColors.fieldFill,
  double height = 60,
  double radius = 8,
  Color? hintColor,
  Color? borderColor,
  double borderWidth = 1,
  double hintSize = 14,
}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium
          .copyWith(color: hintColor ?? AppColors.textSecondary, fontSize: hintSize),
      isDense: true,
      filled: true,
      fillColor: fill,
      // Padding vertikal disetel agar kotak terisi penuh setinggi kartu desain.
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: (height - 22) / 2),
      border: _border(radius, borderColor, borderWidth),
      enabledBorder: _border(radius, borderColor, borderWidth),
      focusedBorder: _border(radius, AppColors.primary, 1.5),
      errorStyle: const TextStyle(fontSize: 11, color: AppColors.error),
      counterText: '',
    );

OutlineInputBorder _border(double radius, Color? color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );

/// Tombol utama hijau (radius 16) sesuai PNG auth.
class DesignButton extends StatelessWidget {
  const DesignButton({
    super.key,
    required this.label,
    this.onPressed,
    this.busy = false,
    this.fontSize = 16,
    this.radius = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final double fontSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: busy ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primary,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      child: busy
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Text(
              label,
              style: AppTextStyles.buttonText.copyWith(fontSize: fontSize),
            ),
    );
  }
}

/// Kotak hijau 44x44 di kiri atas (radius 9) sesuai PNG register/lupa/OTP.
class DesignBackButton extends StatelessWidget {
  const DesignBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(12), // fit kurva PNG 13,0 (bias 0,9)
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pop(context),
        child: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
      ),
    );
  }
}

/// Pemberitahuan singkat yang konsisten: banner di ATAS layar (tidak menutupi
/// navigasi Android maupun tautan di bawah kanvas), satu pesan pada satu waktu,
/// dan dibersihkan saat pindah halaman atau saat banner disentuh.
/// Sengaja tanpa Timer: umur banner ditentukan oleh aksi pengguna/navigasi,
/// sehingga tidak ada timer yang tertinggal saat widget dibuang.
OverlayEntry? _authNoticeEntry;

void clearAuthNotices(BuildContext context) {
  _authNoticeEntry?.remove();
  _authNoticeEntry = null;
  ScaffoldMessenger.of(context).clearSnackBars();
}

void showAuthNotice(BuildContext context, String message, {bool error = false}) {
  clearAuthNotices(context);
  final overlay = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.paddingOf(ctx).top + 12,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () => clearAuthNotices(ctx),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: error ? AppColors.error : AppColors.primaryDark,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Icon(error ? Icons.error_outline : Icons.info_outline, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  _authNoticeEntry = entry;
  overlay.insert(entry);
}

/// Tombol masuk sosial 158x54 sesuai PNG: logo asli hasil crop + label hijau.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    super.key,
    required this.label,
    required this.logoAsset,
    required this.logoWidth,
    this.logoGap = 8,
    this.labelSize = 20,
    required this.onPressed,
  });

  final String label;
  final String logoAsset;
  final double logoWidth;
  final double logoGap; // desain: Google 9 px, Apple 17 px
  /// Ukuran label: tinta PNG "Google" 65 px / "Apple" 53 px -> Urbanist 20 px.
  final double labelSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(11), // PNG 11,3
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onPressed,
        // FittedBox: saat teks sistem diperbesar, logo + label mengecil
        // bersama alih-alih meluber keluar tombol 157x55.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(logoAsset, width: logoWidth, height: 24, filterQuality: FilterQuality.high),
              SizedBox(width: logoGap),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.authDividerText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keterangan jujur bahwa alur belum didukung server (K1 Fase 1).
class BackendNotice extends StatelessWidget {
  const BackendNotice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTextStyles.caption.copyWith(height: 1.35),
    );
  }
}

/// Input OTP 6 kotak (52x56) dengan satu field transparan di atasnya.
class OtpBoxes extends StatelessWidget {
  const OtpBoxes({super.key, required this.controller, this.focusNode, this.length = 6});

  final TextEditingController controller;
  final FocusNode? focusNode;
  final int length;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final text = value.text;
        return Stack(
          children: [
            Row(
              children: [
                for (var i = 0; i < length; i++)
                  Container(
                    width: 52,
                    height: 56,
                    margin: EdgeInsets.only(right: i == length - 1 ? 0 : 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      i < text.length ? text[i] : '',
                      style: AppTextStyles.headingMedium,
                    ),
                  ),
              ],
            ),
            // Field asli: transparan, menerima ketukan & keyboard di area kotak.
            SizedBox(
              width: length * 52 + (length - 1) * 14,
              height: 56,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                keyboardType: TextInputType.number,
                maxLength: length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(color: Colors.transparent, fontSize: 30),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
