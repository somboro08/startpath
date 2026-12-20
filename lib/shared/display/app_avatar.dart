import 'package:flutter/material.dart';

import '../../design/design.dart';

/// Initials avatar; background from ink100–ink300 by index.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.size = 32,
    this.colorIndex = 0,
  });

  final String name;
  final double size;
  final int colorIndex;

  static const _palette = [
    AppColors.ink100,
    AppColors.ink200,
    AppColors.ink300,
  ];

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = _palette[colorIndex % 3]; // stick to ink100/200/300
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: AppText.caption.copyWith(
          color: AppColors.ink800,
          fontSize: size * 0.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.names,
    this.size = 28,
    this.max = 4,
  });

  final List<String> names;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = names.take(max).toList();
    final extra = names.length - shown.length;
    return SizedBox(
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * (size * 0.65),
              child: AppAvatar(
                name: shown[i],
                size: size,
                colorIndex: i,
              ),
            ),
          if (extra > 0)
            Positioned(
              left: shown.length * (size * 0.65),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.ink100,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink200),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: AppText.caption.copyWith(fontSize: size * 0.3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
