import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bilah navigasi 5 tab sesuai desain resmi `Bottom navigation.png`.
///
/// Geometri terukur pada PNG 412x84: bar putih penuh, item pertama berpusat di
/// x=59,5 lalu setiap 73 px (5 item, inset 23 px kiri/kanan), pill aktif 50x30
/// radius 10 di y=11, ikon 24 px di dalam pill, label 11 px mulai y=51.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double barHeight = 84;
  static const double _sideInset = 23;
  static const double _itemWidth = 73;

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
        return Container(
          color: AppColors.surface,
          // Desain 412x921 tidak memuat bilah sistem Android: konten tab hanya
          // sampai y=62 dari 84, jadi 22 px bawahnya memang area kosong tempat
          // gesture handle sistem duduk. Menambah padding inset akan membuat
          // bilah 23 px lebih tinggi daripada desain.
          padding: EdgeInsets.zero,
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
                      child: Row(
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

class _NavItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final iconColor =
        active ? AppColors.navActiveIcon : AppColors.navInactiveIcon;
    final labelColor =
        active ? AppColors.navActiveLabel : AppColors.navInactiveLabel;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          const SizedBox(height: 11),
          Container(
            width: 50,
            height: 30,
            decoration: BoxDecoration(
              color: active ? AppColors.navPill : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                child: Image.asset(
                  icon,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}
