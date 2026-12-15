import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Modal bottom sheet for adding a new payment card on `05D`.
class AddCardBottomSheet extends StatefulWidget {
  const AddCardBottomSheet({
    required this.onAddCard,
    super.key,
  });

  final void Function(String cardNumberDigits, String expiry) onAddCard;

  static Future<void> show(
    BuildContext context, {
    required void Function(String cardNumberDigits, String expiry) onAddCard,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => AddCardBottomSheet(onAddCard: onAddCard),
    );
  }

  @override
  State<AddCardBottomSheet> createState() => _AddCardBottomSheetState();
}

class _AddCardBottomSheetState extends State<AddCardBottomSheet> {
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _numberController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final digits = _numberController.text.replaceAll(RegExp(r'\D'), '');
    final expiry = _expiryController.text.trim();

    if (digits.length < 4) {
      setState(() {
        _errorMessage = l10n.cardDigitsError;
      });
      return;
    }

    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry)) {
      setState(() {
        _errorMessage = l10n.cardExpiryError;
      });
      return;
    }

    widget.onAddCard(digits, expiry);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: colors.onSurface.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.onSurface.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.addNewCardTitle,
                    style: textTheme.displaySmall?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.onSurface.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('add_card_number_field'),
                controller: _numberController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d\s]')),
                  LengthLimitingTextInputFormatter(19),
                ],
                style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  labelText: l10n.cardNumberLabel,
                  hintText: '4242 4242 4242 5678',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('add_card_expiry_field'),
                controller: _expiryController,
                keyboardType: TextInputType.datetime,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(5),
                ],
                style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  labelText: l10n.expiryLabel,
                  hintText: '12/29',
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.statusDanger,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _submit,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: radii.buttonBorderRadius,
                  ),
                  child: Text(
                    l10n.saveCard,
                    style: textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
