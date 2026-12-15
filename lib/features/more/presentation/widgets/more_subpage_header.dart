import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';

/// Top bar with circular back button and centered title for `05C` and `05D`.
class MoreSubpageHeader extends StatelessWidget {
  const MoreSubpageHeader({
    required this.title,
    required this.onBack,
    super.key,
  });

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: Semantics(
            button: true,
            label: context.l10n.backLabel,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.onSurface.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.chevron_left_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        Text(
          title,
          style: textTheme.displaySmall?.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(width: 36, height: 36),
      ],
    );
  }
}
