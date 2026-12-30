import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palet & primitif terukur dari PNG resmi (kontrol perangkat.png,
/// jadwal perangkat.png, tambah jadwal.png). Semua angka = piksel desain.
class DColor {
  const DColor._();

  static const bg = Color(0xFFF1EFE8);
  static const ink = Color(0xFF183D30); // judul halaman
  static const inkSoft = Color(0xFFA6B0A7); // subjudul halaman
  static const cardTitle = Color(0xFF294438);
  static const body = Color(0xFF63766F);
  static const label = Color(0xFF50675C); // label huruf besar
  static const green = Color(0xFF168D68); // isi tombol, track switch
  static const greenText = Color(0xFF167B5B);
  static const greenSoft = Color(0xFFE8F4ED); // kotak ikon
  static const banner = Color(0xFFE7F3EA); // pita info (3 PNG diukur)
  static const greenMuted = Color(0xFF236348);
  static const greenLink = Color(0xFF50A78D);
  static const greenPale = Color(0xFF7E9A8B);
  static const trackOff = Color(0xFFD3DCD6);
  static const trackDisabled = Color(0xFFE4E7E3);
  static const danger = Color(0xFFB14B42); // "Hapus Perangkat" diukur

  // --- Toko ekspor 390 px: kebun saya 1/2, tambah tanaman, detail tanaman.
  // Latar ekspor ini terukur #F5F5EF, bukan #F1EFE8 seperti ekspor 412 px.
  static const bgGarden = Color(0xFFF5F5EF);
  static const inkDeep = Color(0xFF203D31); // judul kartu & angka
  static const muted = Color(0xFF718178); // label kecil di dalam kartu
  static const paleText = Color(0xFFB7C0B8); // subjudul halaman
  static const hintFaint = Color(0xFFB3BBB3); // placeholder input
  static const panelSoft = Color(0xFFE8F3E9); // panel estimasi panen
  static const selectedSoft = Color(0xFFEAF4ED); // kartu jenis terpilih
}

/// Teks pada koordinat desain. [y] = tepi atas tinta huruf di PNG; kotak teks
/// Flutter duduk ~0,22 em lebih tinggi, jadi digeser naik agar baris teks
/// mendarat di baris piksel yang sama dengan desain.
class DText extends StatelessWidget {
  const DText(
    this.text, {
    super.key,
    this.x = 0,
    this.y = 0,
    this.width = 320,
    this.size = 13,
    this.color = DColor.ink,
    this.weight = FontWeight.w500,
    this.align = TextAlign.left,
    this.maxLines = 1,
    this.lineHeight = 1.15,
    this.letterSpacing,
    this.fontFamily = 'Urbanist',
  });

  final String text;
  final double x;
  final double y;
  final double width;
  final double size;
  final Color color;
  final FontWeight weight;
  final TextAlign align;
  final int maxLines;
  final double lineHeight;
  final double? letterSpacing;
  final String fontFamily;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y - size * 0.22,
        width: width,
        child: Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: size,
            height: lineHeight,
            color: color,
            fontWeight: weight,
            letterSpacing: letterSpacing,
            fontFamily: fontFamily,
          ),
        ),
      );
}

/// Kotak/kartu pada koordinat desain.
class DBox extends StatelessWidget {
  const DBox({
    super.key,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.color = Colors.white,
    this.radius = 18,
    this.borderColor,
    this.borderWidth = 1,
    this.child,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final Color color;
  final double radius;
  final Color? borderColor;
  final double borderWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y,
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!, width: borderWidth),
          ),
          child: child,
        ),
      );
}

/// Tombol pil. [onPressed] null = nonaktif (bukan tombol palsu).
class DButton extends StatelessWidget {
  const DButton({
    super.key,
    required this.x,
    required this.y,
    required this.width,
    required this.label,
    this.height = 49,
    this.filled = true,
    this.radius = 25,
    this.fontSize = 15,
    this.color,
    this.icon,
    this.onPressed,
  });

  final double x;
  final double y;
  final double width;
  final String label;
  final double height;
  final bool filled;
  final double radius;
  final double fontSize;

  /// Warna isi tombol; null = hijau utama (tombol bahaya memakai DColor.danger).
  final Color? color;

  /// Ikon opsional di kiri label (mis. unduh pada "Ekspor PDF").
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = filled
        ? (enabled ? (color ?? DColor.green) : const Color(0xFFB7C3BA))
        : Colors.white;
    final fg = filled
        ? Colors.white
        : (enabled ? DColor.greenText : DColor.inkSoft);
    return Positioned(
      left: x,
      top: y,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: filled ? null : Border.all(color: DColor.greenLink),
          ),
          child: Center(
            child: icon == null
                ? Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: fontSize,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: fontSize + 3, color: fg),
                      const SizedBox(width: 10),
                      Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: fontSize,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Sakelar 44x26. Nonaktif bila [onChanged] null — dipakai saat status
/// aktuator belum dilaporkan perangkat (tidak menampilkan ON palsu).
class DSwitch extends StatelessWidget {
  const DSwitch({
    super.key,
    required this.x,
    required this.y,
    this.value = false,
    this.width = 44,
    this.height = 26,
    this.onChanged,
  });

  final double x;
  final double y;
  final bool value;
  final double width;
  final double height;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final track = !enabled
        ? DColor.trackDisabled
        : (value ? DColor.green : DColor.trackOff);
    final knob = width * 0.45;
    return Positioned(
      left: x,
      top: y,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 150),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: knob,
              height: knob,
              margin: EdgeInsets.all((height - knob) / 2),
              decoration: BoxDecoration(
                color: enabled ? Colors.white : const Color(0xFFF5F6F4),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak ikon hijau muda 48x48 (aset resmi hasil potong PNG).
class DIconBox extends StatelessWidget {
  const DIconBox({
    super.key,
    required this.x,
    required this.y,
    required this.asset,
    this.size = 48,
    this.radius = 14,
  });

  final double x;
  final double y;
  final String asset;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y,
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.asset(asset, fit: BoxFit.cover),
        ),
      );
}

/// Tombol kembali (chevron tipis sesuai PNG).
///
/// Desain resmi memakai lingkaran hijau muda 36 px di belakang chevron
/// (Riwayat, Jadwal, Kontrol, dst.); sebagian layar memakai kotak putih
/// membulat dan sebagian lagi chevron polos. [bgColor] null = tanpa latar.
class DBack extends StatelessWidget {
  const DBack({
    super.key,
    required this.x,
    required this.y,
    this.onTap,
    this.bgColor,
    this.bgRadius,
    this.bgSize = 36,
  });

  final double x;
  final double y;
  final VoidCallback? onTap;

  /// Warna latar di belakang chevron. null = chevron polos (Pengaturan Sensor).
  final Color? bgColor;

  /// null = lingkaran; angka = kotak membulat beradius [bgRadius].
  final double? bgRadius;

  /// Diameter lingkaran / sisi kotak latar (px desain).
  final double bgSize;

  @override
  Widget build(BuildContext context) {
    final icon = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: const Center(
        child: Icon(Icons.arrow_back_ios_new, size: 17, color: DColor.ink),
      ),
    );
    if (bgColor == null) {
      return Positioned(
        left: x,
        top: y,
        width: 28,
        height: 28,
        child: icon,
      );
    }
    final pad = (bgSize - 28) / 2;
    return Positioned(
      left: x - pad,
      top: y - pad,
      width: bgSize,
      height: bgSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bgColor,
            shape: bgRadius == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius:
                bgRadius == null ? null : BorderRadius.circular(bgRadius!),
          ),
          child: const Center(
            child: Icon(Icons.arrow_back_ios_new, size: 17, color: DColor.ink),
          ),
        ),
      ),
    );
  }
}

/// Kolom isian pada koordinat desain (kotak putih radius 12).
/// [obscureText] dipakai layar password; [readOnly] + [onTap] untuk pemilih.
class DField extends StatelessWidget {
  const DField({
    super.key,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.controller,
    required this.hint,
    this.keyboard,
    this.inputFormatters,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.showChevron = false,
    this.obscureText = false,
    this.autofocus = false,
    this.onChanged,
    this.fillColor = Colors.white,
    this.borderColor,
    this.inputPadding = const EdgeInsets.only(left: 13, top: 13, bottom: 13),
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? suffix;
  final bool showChevron;
  final bool obscureText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Isi & tepi kotak. Bawaan putih tanpa tepi; layar `pengaturan sensor.png`
  /// memakai isi #F6F8F5 dengan tepi tipis.
  final Color fillColor;
  final Color? borderColor;
  final EdgeInsets inputPadding;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y,
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(12),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  onTap: onTap,
                  keyboardType: keyboard,
                  inputFormatters: inputFormatters,
                  obscureText: obscureText,
                  autofocus: autofocus,
                  onChanged: onChanged,
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: DColor.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: const TextStyle(
                        fontSize: 12, color: DColor.hintFaint),
                    contentPadding: inputPadding,
                  ),
                ),
              ),
              if (suffix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(suffix!,
                      style: const TextStyle(
                          fontSize: 10, color: DColor.inkSoft)),
                ),
              if (showChevron)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.keyboard_arrow_down,
                      size: 16, color: DColor.muted),
                ),
            ],
          ),
        ),
      );
}

/// Baris "belum ada data" di dalam kanvas desain.
class DEmptyRow extends StatelessWidget {
  const DEmptyRow({
    super.key,
    required this.x,
    required this.y,
    required this.width,
    required this.title,
    required this.body,
    this.height = 112,
  });

  final double x;
  final double y;
  final double width;
  final String title;
  final String body;
  final double height;

  @override
  Widget build(BuildContext context) => Positioned(
        left: x,
        top: y,
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: DColor.cardTitle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.3,
                    color: DColor.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
