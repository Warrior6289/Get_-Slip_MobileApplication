import 'package:flutter/material.dart';
import 'package:get_slip_mobile_application/core/constants/app_colors.dart';

class StoreLogoAvatar extends StatelessWidget {
  const StoreLogoAvatar({super.key, required this.storeName, this.size = 44});

  final String storeName;
  final double size;

  Color get _color {
    final name = storeName.toLowerCase();
    if (name.contains('walmart')) return const Color(0xFF0071CE);
    if (name.contains('target')) return const Color(0xFFCC0000);
    if (name.contains('safeway')) return const Color(0xFFE31837);
    if (name.contains('costco')) return const Color(0xFF003DA5);
    return AppColors.primaryPurple;
  }

  String get _initials {
    final words = storeName.trim().split(' ');
    if (words.length >= 2) {
      return '${words.first[0]}${words[1][0]}'.toUpperCase();
    }
    return storeName.isNotEmpty ? storeName[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: _color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.35,
        ),
      ),
    );
  }
}
