import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../widgets/dunda_motion.dart';

/// Screen 17: Dunda — Step 01 / 03 ("The Zed Soundscape / Zambia's Beat, Anywhere You Move")
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_blank code.
class DundaSoundscapeStep1Screen extends StatefulWidget {
  const DundaSoundscapeStep1Screen({super.key});

  @override
  State<DundaSoundscapeStep1Screen> createState() =>
      _DundaSoundscapeStep1ScreenState();
}

class _DundaSoundscapeStep1ScreenState
    extends State<DundaSoundscapeStep1Screen> {
  static const String _heroImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuC7BXP-kwjUdaBp7Md0OdSoT3f_HJS5hnM_rfmLb_AKFoW8dzTI0X2jSiRDTmrutSLiZRikGuQLfHhLP8J8iNI4SkeMeDIP6dFsbGU6BBg_FzJr4yqvkHRQIXaKsREvyQNbjwwoFJO8nSCZAj3vH0JWdpzWlm7mOOkMT4TvawygO6A7PU4udYxAbmC2LAzMdAjH-VnO4Fu92YTPgrccvmIwqhcfxYfMaItLEl2ltA4';

  static const List<double> _possibleBarHeights = [8, 12, 16, 20, 24, 28];

  final List<double> _eqBarHeights = [12, 24, 16, 28, 8]; // h-3, h-6, h-4, h-7, h-2
  final math.Random _random = math.Random(42);
  Timer? _eqTimer;

  bool _isSkipHovered = false;
  bool _isGetStartedHovered = false;
  bool _isGetStartedPressed = false;
  bool _isSignInHovered = false;

  @override
  void initState() {
    super.initState();
    // Dynamic 350ms bar variation per inline JS (`setInterval(..., 350)`)
    _eqTimer = Timer.periodic(const Duration(milliseconds: 350), (_) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _eqBarHeights.length; i++) {
          _eqBarHeights[i] =
              _possibleBarHeights[_random.nextInt(_possibleBarHeights.length)];
        }
      });
    });
  }

  @override
  void dispose() {
    _eqTimer?.cancel();
    super.dispose();
  }

  void _handleGetStarted() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushNamed('/onboarding-step2');
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(
          left: 16, // px-margin
          right: 16,
          top: topPadding,
          bottom: bottomPadding + 48, // pb-space-3xl (3rem = 48px)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Progress & Skip Navigation
            _buildTopProgressAndSkipBar(),

            // 2. Hero Visual Card
            _buildHeroVisualCard(),

            // 3. Narrative Header
            _buildNarrativeHeader(),

            // 4. Social Proof Pill
            _buildSocialProofPill(),

            // 5. Value Proposition Deck (Tactile Feature Cards)
            _buildValuePropositionDeck(),

            // 6. Bottom CTA Container
            _buildBottomCtaContainer(),
          ],
        ),
      ),
    );
  }

  /// 1. Top Progress & Skip Navigation (`pt-space-md pb-space-lg`)
  Widget _buildTopProgressAndSkipBar() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 12, // pt-space-md
        bottom: 16, // pb-space-lg
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 3-Segment Indicator (`max-w-[120px]`)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 6, // h-1.5
                    decoration: BoxDecoration(
                      color: DundaColors.primary,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: [
                        BoxShadow(
                          color: DundaColors.primary.withValues(alpha: 0.40),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4), // gap-space-xs
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Skip Button
          MouseRegion(
            onEnter: (_) => setState(() => _isSkipHovered = true),
            onExit: (_) => setState(() => _isSkipHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacementNamed('/home');
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-space-md
                  vertical: 4, // py-space-xs
                ),
                decoration: BoxDecoration(
                  color: _isSkipHovered
                      ? DundaColors.surfaceContainerHigh
                      : DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'Skip',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Hero Visual Card (`w-full h-56 rounded-xl overflow-hidden bg-surface-container-low shadow-xl`)
  Widget _buildHeroVisualCard() {
    return Container(
      height: 224, // h-56
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          DundaNetworkImage(
            url: _heroImageUrl,
            fit: BoxFit.cover,
            errorWidget: Container(
              color: DundaColors.surfaceContainerLow,
              alignment: Alignment.center,
              child: const Icon(
                Icons.album_rounded,
                size: 56,
                color: DundaColors.primary,
              ),
            ),
          ),

          // Vertical Gradient Scrim (`bg-gradient-to-t from-surface-container-low via-surface-container-low/40 to-transparent`)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  DundaColors.surfaceContainerLow,
                  DundaColors.surfaceContainerLow.withValues(alpha: 0.40),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Horizontal Gradient Scrim (`bg-gradient-to-r from-surface-container-lowest/80 via-transparent to-transparent`)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  DundaColors.surfaceContainerLowest.withValues(alpha: 0.80),
                  Colors.transparent,
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Content Overlay (`flex flex-col justify-between p-space-lg`)
          Padding(
            padding: const EdgeInsets.all(16), // p-space-lg
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Badge Overlay (`100% Proudly Zambian Audio`)
                ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12, // px-space-md
                        vertical: 4, // py-space-xs
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerLowest
                            .withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: DundaColors.primary,
                          ),
                          const SizedBox(width: 4), // gap-space-xs
                          Flexible(
                            child: Text(
                              'PROUDLY ZAMBIAN',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurface,
                                letterSpacing: 0.05 * 10, // tracking-wider
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Live Sonic Equalizer Overlay
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Sonic Deck Ready Badge
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8), // rounded-lg
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12, // px-space-md
                            vertical: 4, // py-space-xs
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerHighest
                                .withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const PingDot(
                                size: 8, // w-2 h-2
                                color: DundaColors.primary,
                              ),
                              const SizedBox(width: 4), // gap-space-xs
                              Text(
                                'READY TO PLAY',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Equalizer Bars (`#hero-equalizer`)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4), // rounded
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Container(
                          height: 28, // h-7
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // px-space-sm
                            vertical: 4, // py-1
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerLowest
                                .withValues(alpha: 0.70),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 0; i < _eqBarHeights.length; i++) ...[
                                if (i > 0) const SizedBox(width: 4), // gap-1
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  width: 4, // w-1
                                  height: (_eqBarHeights[i] - 8).clamp(4.0, 20.0),
                                  decoration: BoxDecoration(
                                    color: (i == 2 || i == 4)
                                        ? DundaColors.primaryFixedDim
                                        : DundaColors.primary,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Narrative Header (`mt-space-xl`)
  Widget _buildNarrativeHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 24), // mt-space-xl
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'STEP 01 / 03',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  letterSpacing: 0.10 * 10, // tracking-widest
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs
              Text(
                '•',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  "Zambia's Music Home",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4), // gap-space-xs
          Text(
            "Zambia's Beat, Anywhere You Move",
            style: DundaTypography.headlineXl(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 4), // gap-space-xs
          Text(
            'Listen to 50,000+ Zambian songs, live FM radio, and local podcasts without worrying about data.',
            style: DundaTypography.bodyMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Social Proof Pill (`mt-space-md`)
  Widget _buildSocialProofPill() {
    return Padding(
      padding: const EdgeInsets.only(top: 12), // mt-space-md
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12, // px-space-md
            vertical: 4, // py-space-xs
          ),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🇿🇲',
                style: TextStyle(fontSize: 16, height: 1.0),
              ),
              const SizedBox(width: 8), // gap-space-sm
              Flexible(
                child: Text(
                  'Joined by 180,000+ listeners across Lusaka, Kitwe & Ndola',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 5. Value Proposition Deck (Tactile Feature Cards — `mt-space-xl`)
  Widget _buildValuePropositionDeck() {
    return Padding(
      padding: const EdgeInsets.only(top: 24), // mt-space-xl
      child: Column(
        children: [
          // Feature 1: Live FM
          _buildFeatureCard(
            icon: Icons.radio_rounded,
            title: 'Live Zed FM Studios',
            badgeText: 'LIVE',
            badgeBg: DundaColors.secondaryContainer.withValues(alpha: 0.20),
            badgeFg: DundaColors.secondary,
            description:
                'Tune into Flava FM, Q-FM, Phoenix & Hot FM with direct studio WhatsApp shout-outs.',
          ),
          const SizedBox(height: 12), // gap-space-md

          // Feature 2: Zero Data
          _buildFeatureCard(
            icon: Icons.signal_cellular_alt_rounded,
            title: 'Zero Data Bundles',
            badgeText: 'AIRTEL & MTN',
            badgeBg: DundaColors.primaryContainer.withValues(alpha: 0.20),
            badgeFg: DundaColors.primary,
            description:
                'Stream data-free or cache tracks with instant mobile money renewals via MTN MoMo.',
          ),
          const SizedBox(height: 12), // gap-space-md

          // Feature 3: Smart Minibus Mode
          _buildFeatureCard(
            icon: Icons.directions_bus_rounded,
            title: 'Smart Minibus Mode',
            badgeText: 'OFFLINE',
            badgeBg: DundaColors.surfaceContainerHighest,
            badgeFg: DundaColors.onSurfaceVariant,
            description:
                'Rich bass and one-tap offline listening made for your daily ride.',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String badgeText,
    required Color badgeBg,
    required Color badgeFg,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, // w-11
            height: 44, // h-11
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 24,
              color: DundaColors.primary,
            ),
          ),
          const SizedBox(width: 12), // gap-space-md
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4, // px-space-xs
                        vertical: 2, // py-0.5
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badgeText,
                        style: DundaTypography.labelSm(
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2), // mt-0.5
                Text(
                  description,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 6. Bottom CTA Container (`mt-space-2xl`)
  Widget _buildBottomCtaContainer() {
    return Padding(
      padding: const EdgeInsets.only(top: 32), // mt-space-2xl
      child: Column(
        children: [
          // Get Started Button (`#next-step-btn`)
          MouseRegion(
            onEnter: (_) => setState(() => _isGetStartedHovered = true),
            onExit: (_) => setState(() => _isGetStartedHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isGetStartedPressed = true),
              onTapUp: (_) => setState(() => _isGetStartedPressed = false),
              onTapCancel: () => setState(() => _isGetStartedPressed = false),
              onTap: _handleGetStarted,
              child: AnimatedScale(
                scale: _isGetStartedPressed ? 0.98 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: DundaShimmerSweep(
                  borderRadius: BorderRadius.circular(9999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 56, // h-14
                    decoration: BoxDecoration(
                      color: _isGetStartedHovered
                          ? DundaColors.primaryFixedDim
                          : DundaColors.primary,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: DundaElevation.emeraldGlow(alpha: 0.25),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Get Started',
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: DundaColors.onPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12), // gap-space-md

          // Secondary Sign In Button
          MouseRegion(
            onEnter: (_) => setState(() => _isSignInHovered = true),
            onExit: (_) => setState(() => _isSignInHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushNamed('/login');
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-space-md
                  vertical: 4, // py-space-xs
                ),
                child: RichText(
                  text: TextSpan(
                    style: DundaTypography.bodyMd(
                      color: _isSignInHovered
                          ? DundaColors.onSurface
                          : DundaColors.onSurfaceVariant,
                    ),
                    children: [
                      const TextSpan(text: 'Already have an account? '),
                      TextSpan(
                        text: 'Sign In',
                        style: DundaTypography.titleSm(
                          color: DundaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
