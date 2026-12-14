import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Full-screen Ocean-Teal glassmorphism backdrop with soft ambient radial
/// glow orbs and subtle geometric ring accents that adapt to Light & Dark mode.
class OceanGlassBackdrop extends StatelessWidget {
  const OceanGlassBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  AppColors.darkGlassStart,
                  AppColors.darkGlassMid,
                  AppColors.darkGlassEnd,
                ]
              : const [
                  AppColors.lightGlassStart,
                  AppColors.lightGlassMid,
                  AppColors.lightGlassEnd,
                ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Top-right soft aqua glow orb
                  Positioned(
                    right: -64,
                    top: -52,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.sageAqua.withAlpha(isDark ? 55 : 95),
                            AppColors.sageAqua.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Subtle top-right translucent ring
                  Positioned(
                    right: -34,
                    top: 30,
                    child: Container(
                      width: 165,
                      height: 165,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withAlpha(14)
                              : Colors.white.withAlpha(125),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                  // Mid-left soft ocean-teal orb
                  Positioned(
                    left: -82,
                    top: 230,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.slateTeal.withAlpha(isDark ? 42 : 52),
                            AppColors.slateTeal.withAlpha(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom-right subtle sky-aqua orb
                  Positioned(
                    right: -50,
                    bottom: -40,
                    child: Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            (isDark
                                    ? AppColors.sageAqua
                                    : const Color(0xFF38BDF8))
                                .withAlpha(isDark ? 36 : 55),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom-left faint decorative ring
                  Positioned(
                    left: -48,
                    bottom: 90,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withAlpha(10)
                              : Colors.white.withAlpha(110),
                          width: 1.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Reusable frosted glass icon container for app bar action buttons.
class GlassIconButtonBox extends StatelessWidget {
  const GlassIconButtonBox({
    super.key,
    required this.child,
    this.borderRadius = 13,
  });

  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withAlpha(18)
            : Colors.white.withAlpha(185),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(32)
              : Colors.white.withAlpha(235),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(85)
                : AppColors.midnightTop.withAlpha(32),
            blurRadius: 14,
            spreadRadius: 0.5,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.sageAqua.withAlpha(isDark ? 24 : 18),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Helper to wrap focal containers with a real frosted blur + translucent rim.
class FrostedGlassPanel extends StatelessWidget {
  const FrostedGlassPanel({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.blurSigma = 14,
    this.enableBlur = false,
    this.useDarkHeroTint = false,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double blurSigma;
  final bool enableBlur;
  final bool useDarkHeroTint;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradientColors = useDarkHeroTint
        ? (isDark
            ? [
                Colors.white.withAlpha(24),
                Colors.white.withAlpha(10),
              ]
            : [
                const Color(0xFF0A2A43).withAlpha(235),
                const Color(0xFF14526B).withAlpha(222),
              ])
        : (isDark
            ? [
                Colors.white.withAlpha(22),
                Colors.white.withAlpha(10),
              ]
            : [
                Colors.white.withAlpha(212),
                Colors.white.withAlpha(152),
              ]);

    final borderColor = useDarkHeroTint
        ? Colors.white.withAlpha(isDark ? 42 : 70)
        : (isDark ? Colors.white.withAlpha(34) : Colors.white.withAlpha(235));

    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: child,
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(115)
                : AppColors.midnightTop.withAlpha(useDarkHeroTint ? 68 : 36),
            blurRadius: 26,
            spreadRadius: 1,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.sageAqua.withAlpha(useDarkHeroTint ? 32 : 18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: enableBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: inner,
              )
            : inner,
      ),
    );
  }
}

/// Wraps page content in a vertically centered scrollable container with
/// equal visual top and bottom spacing above the floating navigation dock.
class CenteredPageScroll extends StatelessWidget {
  const CenteredPageScroll({
    super.key,
    required this.child,
    this.horizontalPadding = 0,
    this.verticalMargin = 20,
    this.dockReserve = 86,
  });

  final Widget child;
  final double horizontalPadding;
  final double verticalMargin;
  final double dockReserve;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPad = verticalMargin + dockReserve + bottomInset;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final innerMinHeight =
              (constraints.maxHeight - verticalMargin - bottomPad)
                  .clamp(0.0, double.infinity);
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalMargin,
              horizontalPadding,
              bottomPad,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: innerMinHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [child],
              ),
            ),
          );
        },
      ),
    );
  }
}
