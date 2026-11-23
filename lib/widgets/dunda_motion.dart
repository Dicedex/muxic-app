import 'package:flutter/material.dart';
import '../main.dart';

/// Standardized elevation and ambient glow shadow presets matching Dunda's
/// clean, light frosted-glass UI (as seen in Radio).
class DundaElevation {
  static List<BoxShadow> cardLow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> cardHigh = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.10),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> floatingPlayer = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.12),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: DundaColors.secondary.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> emeraldGlow({double alpha = 0.28, double blur = 20}) =>
      [
        BoxShadow(
          color: DundaColors.primaryContainer.withValues(alpha: alpha),
          blurRadius: blur,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> amberGlow({double alpha = 0.26, double blur = 16}) => [
        BoxShadow(
          color: DundaColors.secondaryContainer.withValues(alpha: alpha),
          blurRadius: blur,
          offset: const Offset(0, 4),
        ),
      ];
}

/// Smooth GPU-friendly shimmer placeholder for loading artwork, avatars, and cards.
class DundaShimmer extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final Color? baseColor;
  final Color? highlightColor;
  final Widget? child;

  const DundaShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.baseColor,
    this.highlightColor,
    this.child,
  });

  @override
  State<DundaShimmer> createState() => _DundaShimmerState();
}

class _DundaShimmerState extends State<DundaShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.baseColor ?? DundaColors.surfaceContainerHigh;
    final highlight = widget.highlightColor ?? DundaColors.surfaceBright;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = (_controller.value * 2.4) - 1.2;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.shape,
            borderRadius:
                widget.shape == BoxShape.circle ? null : widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, -0.3),
              end: Alignment(slide + 0.8, 0.3),
              colors: [base, highlight, base],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Subtle periodic light-sweep shimmer overlay for VIP banners, Spotlight cards, and CTAs.
class DundaShimmerSweep extends StatefulWidget {
  final Widget child;
  final Color? shimmerColor;
  final Duration duration;
  final BorderRadius? borderRadius;

  const DundaShimmerSweep({
    super.key,
    required this.child,
    this.shimmerColor,
    this.duration = const Duration(milliseconds: 3200),
    this.borderRadius,
  });

  @override
  State<DundaShimmerSweep> createState() => _DundaShimmerSweepState();
}

class _DundaShimmerSweepState extends State<DundaShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.shimmerColor ?? Colors.white;
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                // Sweep across during the first 45% of the cycle, pause for the rest
                if (t > 0.45) {
                  return const SizedBox.shrink();
                }
                final progress = (t / 0.45) * 2.8 - 1.4;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(progress - 0.45, -0.4),
                      end: Alignment(progress + 0.45, 0.4),
                      colors: [
                        Colors.transparent,
                        color.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

/// Network image with built-in animated shimmer placeholder and smooth fade-in.
class DundaNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Widget? errorWidget;

  const DundaNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final image = Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return DundaShimmer(
          width: width,
          height: height,
          borderRadius: borderRadius,
        );
      },
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (_, __, ___) {
        final p = DundaPalette.of(context);
        return errorWidget ??
            Container(
              width: width,
              height: height,
              color: p.cardSubtle,
              alignment: Alignment.center,
              child: Icon(
                Icons.music_note_rounded,
                color: p.accent,
                size: 24,
              ),
            );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }
    return image;
  }
}

/// Smooth staggered entrance animation (subtle slide-up + fade-in) on mount.
class DundaStaggeredEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const DundaStaggeredEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 340),
    this.offsetY = 12,
  });

  @override
  State<DundaStaggeredEntrance> createState() => _DundaStaggeredEntranceState();
}

class _DundaStaggeredEntranceState extends State<DundaStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.72, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Custom smooth slide-and-fade route transition for all Dunda navigation.
class DundaPageTransitionsBuilder extends PageTransitionsBuilder {
  const DundaPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Shared ThemeData factory (Crisp High-Contrast Light Mode) with smooth transitions.
ThemeData buildDundaTheme({Color? scaffoldBackgroundColor}) {
  return ThemeData.light(useMaterial3: true).copyWith(
    scaffoldBackgroundColor:
        scaffoldBackgroundColor ?? DundaLightColors.surface,
    colorScheme: const ColorScheme.light(
      primary: DundaLightColors.primary,
      onPrimary: DundaLightColors.onPrimary,
      secondary: DundaLightColors.secondary,
      onSecondary: DundaLightColors.onSecondary,
      surface: DundaLightColors.surface,
      onSurface: DundaLightColors.onSurface,
      surfaceContainerLowest: DundaLightColors.surfaceContainerLowest,
      surfaceContainerLow: DundaLightColors.surfaceContainerLow,
      surfaceContainer: DundaLightColors.surfaceContainer,
      surfaceContainerHigh: DundaLightColors.surfaceContainerHigh,
      surfaceContainerHighest: DundaLightColors.surfaceContainerHighest,
      outline: DundaLightColors.outline,
      outlineVariant: DundaLightColors.outlineVariant,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DundaLightColors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DundaLightColors.onSurface,
      contentTextStyle: DundaTypography.bodyMd(
        color: DundaLightColors.surfaceContainer,
      ).copyWith(fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: DundaLightColors.surfaceDim.withValues(alpha: 0.9),
      thickness: 1,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: DundaPageTransitionsBuilder(),
        TargetPlatform.iOS: DundaPageTransitionsBuilder(),
        TargetPlatform.windows: DundaPageTransitionsBuilder(),
        TargetPlatform.macOS: DundaPageTransitionsBuilder(),
        TargetPlatform.linux: DundaPageTransitionsBuilder(),
      },
    ),
  );
}

/// Shared Dark Mode ThemeData factory (#121212 background, #181818 cards, #1ED760 Spotify Green primary).
ThemeData buildDundaDarkTheme({Color? scaffoldBackgroundColor}) {
  return ThemeData.dark(useMaterial3: true).copyWith(
    scaffoldBackgroundColor:
        scaffoldBackgroundColor ?? DundaDarkColors.surface,
    colorScheme: const ColorScheme.dark(
      primary: DundaDarkColors.primary,
      onPrimary: DundaDarkColors.onPrimary,
      secondary: DundaDarkColors.secondary,
      onSecondary: DundaDarkColors.onSecondary,
      surface: DundaDarkColors.surface,
      onSurface: DundaDarkColors.onSurface,
      surfaceContainerLowest: DundaDarkColors.surfaceContainerLowest,
      surfaceContainerLow: DundaDarkColors.surfaceContainerLow,
      surfaceContainer: DundaDarkColors.surfaceContainer,
      surfaceContainerHigh: DundaDarkColors.surfaceContainerHigh,
      surfaceContainerHighest: DundaDarkColors.surfaceContainerHighest,
      outline: DundaDarkColors.outline,
      outlineVariant: DundaDarkColors.outlineVariant,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DundaDarkColors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DundaDarkColors.surfaceContainerHighest,
      contentTextStyle: DundaTypography.bodyMd(
        color: DundaDarkColors.onSurface,
      ).copyWith(fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: DundaDarkColors.outlineVariant.withValues(alpha: 0.8),
      thickness: 1,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: DundaPageTransitionsBuilder(),
        TargetPlatform.iOS: DundaPageTransitionsBuilder(),
        TargetPlatform.windows: DundaPageTransitionsBuilder(),
        TargetPlatform.macOS: DundaPageTransitionsBuilder(),
        TargetPlatform.linux: DundaPageTransitionsBuilder(),
      },
    ),
  );
}

/// Uniform two-button action bar used across hero banners (Home, Radio, Podcasts)
/// so both primary and secondary banner buttons always share identical dimensions.
class DundaHeroBannerActionRow extends StatelessWidget {
  final Widget primary;
  final Widget secondary;

  const DundaHeroBannerActionRow({
    super.key,
    required this.primary,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Row(
        children: [
          Expanded(child: primary),
          const SizedBox(width: 12),
          Expanded(child: secondary),
        ],
      ),
    );
  }
}

/// Standardized hero banner pill button (`height: 44`, full width of slot).
class DundaBannerButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool isActive;

  const DundaBannerButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isPrimary = false,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final fgColor = isPrimary
        ? p.onPrimary
        : (isActive ? p.primary : p.onSurface);

    return PressableScaleButton(
      pressedScale: 0.95,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: isPrimary
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    DundaColors.primary,
                    DundaColors.primaryFixedDim,
                  ],
                ),
                borderRadius: BorderRadius.circular(9999),
                boxShadow: DundaElevation.emeraldGlow(alpha: 0.25, blur: 18),
              )
            : BoxDecoration(
                color: isActive
                    ? p.primary.withValues(alpha: 0.16)
                    : p.cardElevated,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: isActive ? p.primary.withValues(alpha: 0.5) : p.border,
                ),
                boxShadow: p.cardShadow,
              ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fgColor),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: DundaTypography.labelMd(
                  color: fgColor,
                  fontWeight: isPrimary ? FontWeight.w800 : FontWeight.w700,
                ).copyWith(letterSpacing: isPrimary ? 0.8 : 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
