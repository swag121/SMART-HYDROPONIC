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
}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: hintColor ?? AppColors.textSecondary),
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
