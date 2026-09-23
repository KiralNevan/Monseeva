import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Avatar bulat berwarna untuk kategori.
class CategoryAvatar extends StatelessWidget {
  final String icon;
  final Color? colorOverride;
  final double size;
  final VoidCallback? onTap;

  const CategoryAvatar({
    super.key,
    required this.icon,
    this.colorOverride,
    this.size = 32,
    this.onTap,
  });

  Color get _color => colorOverride ?? AppColors.getCategoryColor(icon);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(
            color: _color.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            icon,
            style: TextStyle(fontSize: size * 0.5),
          ),
        ),
      ),
    );
  }
}
