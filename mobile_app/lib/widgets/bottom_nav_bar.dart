import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bilah navigasi 5 tab sesuai desain resmi `Bottom navigation.png`.
///
/// Geometri terukur pada PNG 412x84: bar putih penuh, item pertama berpusat di
/// x=59,5 lalu setiap 73 px (5 item, inset 23 px kiri/kanan), pill aktif 50x30
/// radius 10 di y=11, ikon 24 px di dalam pill, label 11 px mulai y=51.
///
/// Pill aktif digambar satu lapis di belakang ikon dan meluncur dengan
/// [AnimatedPositioned] saat tab berganti; ikon aktif sedikit membesar dan
/// label aktif lebih tebal agar status terpilih terbaca jelas.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double barHeight = 84;
  static const double _sideInset = 23;
  static const double _itemWidth = 73;
  static const double _pillWidth = 50;
  static const double _pillHeight = 30;
  static const double _pillTop = 11;

  static const List<String> labels = [
    'Beranda',
    'Kontrol',
    'Jadwal',
    'Statistik',
    'Profil',
  ];

  static const List<String> _assets = [
    'assets/images/nav/beranda.png',
    'assets/images/nav/kontrol.png',
    'assets/images/nav/jadwal.png',
    'assets/images/nav/statistik.png',
    'assets/images/nav/profil.png',
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Skala sama dengan DesignCanvas: lebar 412 px desain, cap 1,25.
        final scale = (constraints.maxWidth / 412).clamp(0.0, 1.25);
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: Color(0xFFEDF0EA), width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x0F0B3A2A),
                blurRadius: 14,
                offset: Offset(0, -4),
              ),
            ],
          ),
          // Row (bukan Center): Scaffold memberi batang bawah kendala tinggi
          // longgar, dan Center memuai mengisi sisa layar sehingga label tab
          // muncul di tengah. Row tingginya ikut anak (84 px desain).
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 412 * scale,
                height: barHeight * scale,
                // OverflowBox: isi tetap ditata pada 412x84 lalu diskalakan,
                // sama seperti DesignCanvas (Transform.scale tidak mengubah tata
                // letak, jadi tanpa ini Row memakai lebar layar dan overflow).
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: 412,
                  maxWidth: 412,
                  minHeight: barHeight,
                  maxHeight: barHeight,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 412,
                      height: barHeight,
                      child: Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            left: _sideInset +
                                currentIndex * _itemWidth +
                                (_itemWidth - _pillWidth) / 2,
                            top: _pillTop,
                            width: _pillWidth,
                            height: _pillHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.navPill,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1F1D9E75),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(width: _sideInset),
                              for (var i = 0; i < labels.length; i++)
                                SizedBox(
                                  width: _itemWidth,
                                  height: barHeight,
                                  child: _NavItem(
                                    icon: _assets[i],
                                    label: labels[i],
                                    active: i == currentIndex,
                                    onTap: () => onTap(i),
                                  ),
                                ),
                              const SizedBox(width: _sideInset),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final iconColor =
        widget.active ? AppColors.navActiveIcon : AppColors.navInactiveIcon;
    final labelColor =
        widget.active ? AppColors.navActiveLabel : AppColors.navInactiveLabel;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Column(
          children: [
            const SizedBox(height: 11),
            SizedBox(
              width: 50,
              height: 30,
              child: Center(
                child: AnimatedScale(
                  scale: widget.active ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                    child: Image.asset(
                      widget.icon,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: 11,
                height: 1,
                fontWeight:
                    widget.active ? FontWeight.w700 : FontWeight.w500,
                color: labelColor,
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
