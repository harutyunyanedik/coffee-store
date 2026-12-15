import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// 20x20 selection indicator matching Figma `Radio/Active` & `Radio/Default`.
class RadioCheckCircle extends StatelessWidget {
  const RadioCheckCircle({
    required this.isSelected,
    super.key,
  });

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (isSelected) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.check_rounded,
          size: 12,
          color: colors.onPrimary,
        ),
      );
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.onSurface.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
    );
  }
}
