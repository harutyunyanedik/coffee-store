import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../flavors/partner_config.dart';
import '../cubit/splash_cubit.dart';
import '../widgets/splash_brew_emblem.dart';
import '../widgets/splash_pulse_dots.dart';

/// White-label `00 · Splash` screen matching Figma node `49:131` and
/// `Motion Spec / Splash` (`49:282`).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SplashCubit>(
      lazy: false,
      create: (_) => sl<SplashCubit>()..start(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatefulWidget {
  const _SplashView();

  @override
  State<_SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<_SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _sweepController;
  late final Animation<double> _sweepAnimation;
  late final AnimationController _loopController;

  @override
  void initState() {
    super.initState();

    // 0–250ms native launch hold, 250–1050ms brew ring sweep 0° -> 360°.
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..forward();

    _sweepAnimation = CurvedAnimation(
      parent: _sweepController,
      curve: const Interval(
        250 / 1050,
        1.0,
        curve: Curves.easeInOutCubic,
      ),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _sweepController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = sl<PartnerConfig>();
    final colors = context.colors;
    final textTheme = context.textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _sweepAnimation,
                  _loopController,
                ]),
                builder: (context, child) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 48),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SplashBrewEmblem(
                            sweepProgress: _sweepAnimation.value,
                            steamPhase: _loopController.value,
                          ),
                          const SizedBox(height: 26),
                          child!,
                        ],
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SplashPulseDots(phase: _loopController.value),
                          const SizedBox(height: 10),
                          Text(
                            'Brewing your experience...',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: colors.onSurface.withValues(alpha: 0.42),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      config.appName,
                      textAlign: TextAlign.center,
                      style: textTheme.displayLarge?.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        height: 34 / 30,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      config.tagline,
                      textAlign: TextAlign.center,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.68,
                        color: colors.onSurface.withValues(alpha: 0.48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
