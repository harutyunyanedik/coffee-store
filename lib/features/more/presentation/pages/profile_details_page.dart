import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/session/app_session_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_profile.dart';
import '../cubit/more_cubit.dart';
import '../cubit/more_state.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/more_formatters.dart';
import '../widgets/more_subpage_header.dart';

/// Profile Details screen matching Figma `05C · Profile Details`.
class ProfileDetailsPage extends StatelessWidget {
  const ProfileDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MoreCubit>.value(
      value: sl<MoreCubit>(),
      child: const _ProfileDetailsView(),
    );
  }
}

class _ProfileDetailsView extends StatefulWidget {
  const _ProfileDetailsView();

  @override
  State<_ProfileDetailsView> createState() => _ProfileDetailsViewState();
}

class _ProfileDetailsViewState extends State<_ProfileDetailsView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nameFocusNode = FocusNode();
  DateTime? _birthday;
  bool _initializedFromProfile = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
    final cubit = sl<MoreCubit>();
    if (cubit.state.status == MoreLoadStatus.initial) {
      cubit.load();
    } else if (cubit.state.overview != null) {
      _syncFromProfile(cubit.state.overview!.profile);
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _emailController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _syncFromProfile(UserProfile profile) {
    if (_initializedFromProfile) return;
    _initializedFromProfile = true;
    _nameController.text = profile.fullName;
    _emailController.text = profile.email;
    _birthday = profile.birthday;
  }

  void _popOrGoMore(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.more);
    }
  }

  Future<void> _pickBirthday(BuildContext context) async {
    final initial = _birthday ?? DateTime(1998, 5, 14);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _birthday = picked;
      });
    }
  }

  Future<void> _saveChanges(BuildContext context, UserProfile profile) async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty) {
      setState(() {
        _validationError = l10n.fullNameEmptyError;
      });
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() {
        _validationError = l10n.invalidEmailError;
      });
      return;
    }

    setState(() {
      _validationError = null;
    });

    final result = await context.read<MoreCubit>().saveProfile(
          fullName: name,
          email: email,
          birthday: _birthday ?? profile.birthday,
        );

    if (!context.mounted) return;

    result.when(
      success: (_) => _popOrGoMore(context),
      failure: (failure) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await DeleteAccountDialog.show(context);
    if (confirmed != true || !context.mounted) return;

    final result = await context.read<MoreCubit>().deleteAccount();
    if (!context.mounted) return;

    await result.when(
      success: (_) async {
        await context.read<AppSessionCubit>().signOut();
        if (context.mounted) {
          context.go(AppRoutes.more);
        }
      },
      failure: (failure) async {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: BlocConsumer<MoreCubit, MoreState>(
            listenWhen: (prev, next) =>
                prev.overview == null && next.overview != null,
            listener: (context, state) {
              if (state.overview != null) {
                setState(() {
                  _syncFromProfile(state.overview!.profile);
                });
              }
            },
            builder: (context, state) {
              final overview = state.overview;

              if (overview == null &&
                  (state.status == MoreLoadStatus.initial ||
                      state.status == MoreLoadStatus.loading)) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: MoreSubpageHeader(
                        title: l10n.profileDetails,
                        onBack: () => _popOrGoMore(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: colors.primary),
                      ),
                    ),
                  ],
                );
              }

              if (overview == null) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: MoreSubpageHeader(
                        title: l10n.profileDetails,
                        onBack: () => _popOrGoMore(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.failure?.message ??
                                    l10n.unableToLoadProfile,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              GestureDetector(
                                onTap: () => context.read<MoreCubit>().load(),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: radii.buttonBorderRadius,
                                  ),
                                  child: Text(
                                    l10n.retry,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final profile = overview.profile;
              final displayBirthday = _birthday ?? profile.birthday;
              final initials = formatInitials(
                _nameController.text.isNotEmpty
                    ? _nameController.text
                    : profile.fullName,
              );

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                    child: MoreSubpageHeader(
                      title: l10n.profileDetails,
                      onBack: () => _popOrGoMore(context),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _nameFocusNode.requestFocus(),
                                  behavior: HitTestBehavior.opaque,
                                  child: SizedBox(
                                    width: 72,
                                    height: 72,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 72,
                                          height: 72,
                                          decoration: BoxDecoration(
                                            color: colors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            initials,
                                            style: textTheme.displaySmall
                                                ?.copyWith(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w700,
                                              color: colors.onPrimary,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: colors.surface,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: colors.onSurface
                                                    .withValues(alpha: 0.14),
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              Icons.edit_outlined,
                                              size: 12,
                                              color: colors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.memberIdLabel(profile.memberId),
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: colors.onSurface.withValues(
                                      alpha: 0.60,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _EditorialProfileField(
                            label: l10n.fullNameLabel,
                            child: TextField(
                              key: const Key('profile_name_field'),
                              controller: _nameController,
                              focusNode: _nameFocusNode,
                              textCapitalization: TextCapitalization.words,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: colors.textPrimary,
                              ),
                              decoration: InputDecoration.collapsed(
                                hintText: l10n.fullNameHint,
                              ),
                            ),
                          ),
                          _fieldDivider(colors),
                          _EditorialProfileField(
                            label: l10n.phoneNumberLabel,
                            trailing: profile.isPhoneVerified
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.statusSuccess
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      l10n.verifiedBadge,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0,
                                        color: AppColors.statusSuccess,
                                      ),
                                    ),
                                  )
                                : null,
                            child: Text(
                              profile.phoneNumber,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: colors.onSurface.withValues(alpha: 0.62),
                              ),
                            ),
                          ),
                          _fieldDivider(colors),
                          _EditorialProfileField(
                            label: l10n.emailAddressLabel,
                            child: TextField(
                              key: const Key('profile_email_field'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: colors.textPrimary,
                              ),
                              decoration: InputDecoration.collapsed(
                                hintText: l10n.emailAddressHint,
                              ),
                            ),
                          ),
                          _fieldDivider(colors),
                          GestureDetector(
                            onTap: () => _pickBirthday(context),
                            behavior: HitTestBehavior.opaque,
                            child: _EditorialProfileField(
                              label: l10n.birthdayLabel,
                              child: Text(
                                l10n.formatBirthday(displayBirthday),
                                style: textTheme.bodyLarge?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          _fieldDivider(colors),
                          if (_validationError != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _validationError!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.statusDanger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: state.isSavingProfile
                              ? null
                              : () => _saveChanges(context, profile),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: state.isSavingProfile
                                  ? colors.primaryDisabled
                                  : colors.primary,
                              borderRadius: radii.buttonBorderRadius,
                            ),
                            child: Text(
                              state.isSavingProfile
                                  ? l10n.saving
                                  : l10n.saveChanges,
                              style: textTheme.labelLarge?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: state.isDeletingAccount
                              ? null
                              : () => _confirmDeleteAccount(context),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Text(
                              l10n.deleteAccount,
                              style: textTheme.labelLarge?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.statusDanger,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fieldDivider(AppColors colors) {
    return Divider(
      height: 1,
      color: colors.onSurface.withValues(alpha: 0.10),
    );
  }
}

class _EditorialProfileField extends StatelessWidget {
  const _EditorialProfileField({
    required this.label,
    required this.child,
    this.trailing,
  });

  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.66,
                  color: colors.onSurface.withValues(alpha: 0.60),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
