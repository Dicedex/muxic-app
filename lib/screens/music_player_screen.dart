import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';

class DundaMusicPlayerScreen extends StatefulWidget {
  const DundaMusicPlayerScreen({super.key});

  @override
  State<DundaMusicPlayerScreen> createState() => _DundaMusicPlayerScreenState();
}

class _DundaMusicPlayerScreenState extends State<DundaMusicPlayerScreen>
    with SingleTickerProviderStateMixin {
  final DundaStateController _appState = DundaStateController.instance;
  late final AnimationController _vinylController;

  bool get _isPlaying => _appState.isPlaying;
  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _profileAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const String _albumCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDKvyuDvDGDlz7jNt2wDdn-A4Fl9f0lrLxJkvO3yizEc6BoxnX1KJOsZNgPxdr0sQK5nlv7cYmkc8n1RxU6qr0MQ5RHZr4RHDFC13pgM1aN_gMInCMbv_e-fv44nZPRWKIHW0o7ZN_cVpxsgByndyFhXKbVksxNJ9okiF3SP9thBlIqAKjwIYH1upUv8eWJUrBHZnWVaAGXQJ8wb_MmAiuQWFU4g2D8OtjMg5fQwFg';

  static const List<double> _playedWaveformHeights = [
    12, // h-3
    16, // h-4
    24, // h-6
    28, // h-7
    20, // h-5
    32, // h-8
    24, // h-6
    20, // h-5
    28, // h-7
    32, // h-8
    24, // h-6
    16, // h-4
    28, // h-7
    32, // h-8
    20, // h-5
  ];

  static const List<double> _unplayedWaveformHeights = [
    20, // h-5
    16, // h-4
    24, // h-6
    28, // h-7
    12, // h-3
    20, // h-5
    24, // h-6
    16, // h-4
    8, // h-2
  ];

  bool _isTipScaling = false;
  Timer? _tipScaleTimer;

  @override
  void initState() {
    super.initState();
    _vinylController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    if (_appState.isPlaying) {
      _vinylController.repeat();
    }
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _vinylController.dispose();
    _tipScaleTimer?.cancel();
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (_appState.isPlaying) {
      if (!_vinylController.isAnimating) _vinylController.repeat();
    } else {
      _vinylController.stop();
    }
    if (mounted) setState(() {});
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  void _triggerMomoTipBounce() {
    _appState.sendArtistMoMoTip(10);
    _tipScaleTimer?.cancel();
    setState(() => _isTipScaling = true);
    _tipScaleTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() => _isTipScaling = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Player Content (pt-16 pb-safe + pb-12)
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 64,
                bottom: bottomPadding + 48, // pb-12 (3rem = 48px)
              ),
              child: ClipRect(
                child: Stack(
                  children: [
                    // Glowing Mesh Ambient Glow Behind Art
                    // 1. -top-12 (-48) left-1/2 -translate-x-1/2 w-80 h-80 (320x320) bg-primary-container/20 blur-[90px]
                    Positioned(
                      top: -48,
                      left: (screenWidth - 320) / 2,
                      child: IgnorePointer(
                        child: AmbientGlowOrb(
                          width: 320,
                          height: 320,
                          color: DundaColors.primaryContainer
                              .withValues(alpha: 0.20),
                          blurSigma: 60,
                        ),
                      ),
                    ),
                    // 2. top-44 (176) left-1/4 w-72 h-72 (288x288) bg-secondary-container/15 blur-[100px]
                    Positioned(
                      top: 176,
                      left: screenWidth * 0.25,
                      child: IgnorePointer(
                        child: AmbientGlowOrb(
                          width: 288,
                          height: 288,
                          color: DundaColors.secondaryContainer
                              .withValues(alpha: 0.15),
                          blurSigma: 65,
                        ),
                      ),
                    ),
                    // 3. top-60 (240) right-6 (24) w-60 h-60 (240x240) bg-primary/10 blur-[80px]
                    Positioned(
                      top: 240,
                      right: 24,
                      child: IgnorePointer(
                        child: AmbientGlowOrb(
                          width: 240,
                          height: 240,
                          color: DundaColors.primary.withValues(alpha: 0.10),
                          blurSigma: 55,
                        ),
                      ),
                    ),

                    // Foreground Player Sections
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Sheet Header / Context Bar
                        _buildSheetContextBar(),

                        // Centerpiece: Tactile Album Cover & Vinyl Reflection
                        _buildTactileAlbumAndVinylSection(),

                        // Track Metadata & Verified Producer Ribbon
                        _buildTrackMetadataSection(),

                        // Interactive Waveform & Scrubber Section
                        _buildWaveformAndScrubberSection(),

                        // Mechanical Console Transport Controls
                        _buildTransportControlsSection(),

                        // African Mobile High-Utility Action Strip
                        _buildHighUtilityActionStrip(),

                        // Swipe-Up Interactive Drawer Preview
                        _buildSwipeUpLyricsAndTipDrawer(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Fixed Top Header (header)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedTopHeader(topPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTopHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.80),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Go Back + Dunda Logo
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _HeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        size: 24,
                        onTap: _goBack,
                      ),
                      const SizedBox(width: 8), // gap-space-xs + ml-space-xs
                      SizedBox(
                        height: 28, // h-7
                        width: 28,
                        child: Image.network(
                          _dundaLogoUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.graphic_eq_rounded,
                            color: DundaColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Center: Now Playing Studio
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Now Playing Studio',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ),

                  // Right: More Options + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _HeaderIconButton(
                        icon: Icons.more_vert_rounded,
                        size: 22,
                        onTap: () {},
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 32, // w-8
                        height: 32, // h-8
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network(
                          _profileAvatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: DundaColors.surfaceContainerHigh,
                            child: const Icon(
                              Icons.person,
                              size: 18,
                              color: DundaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetContextBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16, // px-gutter
        vertical: 8, // py-space-sm
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Dismiss Player Button (w-10 h-10 rounded-full bg-surface-container-high/80)
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _goBack,
            child: Container(
              width: 40, // w-10
              height: 40, // h-10
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh.withValues(alpha: 0.80),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 24,
                color: DundaColors.onSurface,
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Center Context Title
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8, // w-2
                      height: 8, // h-2
                      decoration: const BoxDecoration(
                        color: DundaColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'NOW PLAYING',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Zed Beats Chart #1',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          // Audio Output / Quality Badges
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Output Switcher (#outputSwitcher)
              _ActiveColorPillButton(
                onTap: () {
                  Navigator.of(context).pushNamed('/studio');
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cast_rounded,
                      size: 16,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Text(
                      'Speaker',
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs

              // Quality Toggle (#qualityToggle)
              _ActiveColorPillButton(
                onTap: () {
                  _appState.cyclePlayerQualityBadge();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      size: 14,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 4), // gap-1
                    Text(
                      _appState.playerQualityBadge,
                      style: DundaTypography.labelSm(
                        color: DundaColors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTactileAlbumAndVinylSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 24, // px-space-xl
        right: 24,
        top: 8, // pt-space-sm
        bottom: 16, // pb-space-lg
      ),
      child: Center(
        child: SizedBox(
          width: 268, // w-64 (256) + space for peeking vinyl disc
          height: 268,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Faux Vinyl Disc peeking edge (-right-3 top-2 w-60 h-60)
              Positioned(
                right: -12,
                top: 8,
                child: RotationTransition(
                  turns: _vinylController,
                  child: Opacity(
                    opacity: 0.85,
                    child: Container(
                      width: 240, // w-60
                      height: 240, // h-60
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.50),
                            blurRadius: 25,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 96, // w-24
                        height: 96, // h-24
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHighest
                              .withValues(alpha: 0.60),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 32, // w-8
                          height: 32, // h-8
                          decoration: const BoxDecoration(
                            color: DundaColors.surfaceDim,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Main Album Sleeve (w-64 h-64 rounded-2xl)
              Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16), // rounded-2xl
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.50),
                      blurRadius: 25,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DundaNetworkImage(
                      url: _albumCoverUrl,
                      fit: BoxFit.cover,
                      errorWidget: Center(
                        child: Icon(
                          Icons.album_rounded,
                          size: 64,
                          color: DundaColors.primary,
                        ),
                      ),
                    ),
                    // Vinyl glossy sheen overlay
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [
                            DundaColors.surfaceContainerLowest
                                .withValues(alpha: 0.40),
                            Colors.transparent,
                            DundaColors.onSurface.withValues(alpha: 0.10),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                    // Live acoustic badge (bottom-3 left-3)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9999),
                        child: BackdropFilter(
                          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // px-space-sm
                              vertical: 2, // py-0.5
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceContainerLowest
                                  .withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6, // w-1.5
                                  height: 6, // h-1.5
                                  decoration: const BoxDecoration(
                                    color: DundaColors.secondaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4), // gap-1
                                Text(
                                  'LIVE STUDIO VIP',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.onSurface,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackMetadataSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-space-lg
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320), // max-w-xs
            child: Text(
              _appState.currentTrack.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: DundaTypography.headlineXl(
                color: DundaColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 4), // mt-space-xs
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed('/artist');
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _appState.currentTrack.artist,
                  style: DundaTypography.titleSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4), // gap-space-xs
                const Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: DundaColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // mt-space-sm
          // Clickable Producer Credit
          PressableScaleButton(
            pressedScale: 0.95,
            onTap: () {
              Navigator.of(context).pushNamed('/artist');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // px-space-md
                vertical: 4, // py-1
              ),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh.withValues(alpha: 0.60),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.equalizer_rounded,
                    size: 15,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Flexible(
                    child: Text(
                      _appState.currentTrack.producerCredit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ).copyWith(
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveformAndScrubberSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 24, // px-space-xl
        right: 24,
        top: 16, // mt-space-lg
      ),
      child: Column(
        children: [
          // Waveform Visualizer Display (h-8 = 32px)
          Opacity(
            opacity: 0.90,
            child: SizedBox(
              height: 32,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 15 Played Bars
                    for (final h in _playedWaveformHeights)
                      Container(
                        width: 4, // w-1
                        height: h,
                        decoration: BoxDecoration(
                          color: DundaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    // Current Scrub Position Indicator
                    Container(
                      width: 6, // w-1.5
                      height: 32, // h-8
                      decoration: BoxDecoration(
                        color: DundaColors.onSurface,
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.80),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    // 9 Unplayed Bars
                    for (final h in _unplayedWaveformHeights)
                      Container(
                        width: 4, // w-1
                        height: h,
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4), // gap-space-xs

          // Dual Scrubber Slider Bar (h-2 = 8px)
          Container(
            width: double.infinity,
            height: 8,
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(9999),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Caching / Buffer indicator (w-[82%])
                FractionallySizedBox(
                  widthFactor: 0.82,
                  heightFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                // Active Played Fill (w-[61%])
                FractionallySizedBox(
                  widthFactor: 0.61,
                  heightFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: DundaColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4), // gap-space-xs

          // Timestamps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '02:18',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '03:45',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransportControlsSection() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 24, // px-space-xl
        right: 24,
        top: 12, // mt-space-md
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Shuffle Toggle (Active)
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {},
            child: const SizedBox(
              width: 40, // w-10
              height: 40, // h-10
              child: Center(
                child: Icon(
                  Icons.shuffle_rounded,
                  size: 22,
                  color: DundaColors.primary,
                ),
              ),
            ),
          ),

          // Skip Previous
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              _appState.previousTrack();
            },
            child: const SizedBox(
              width: 48, // w-12
              height: 48, // h-12
              child: Center(
                child: Icon(
                  Icons.skip_previous_rounded,
                  size: 32,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Master Center Play/Pause Pill Button (#masterPlayBtn)
          PressableScaleButton(
            pressedScale: 0.95,
            onTap: () {
              _appState.togglePlayPause();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 64, // w-16
              height: 64, // h-16
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                shape: BoxShape.circle,
                boxShadow: _isPlaying
                    ? [
                        BoxShadow(
                          color:
                              const Color(0xFF00E676).withValues(alpha: 0.40),
                          blurRadius: 24,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 36,
                color: DundaColors.onPrimary,
              ),
            ),
          ),

          // Skip Next
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              _appState.nextTrack();
            },
            child: const SizedBox(
              width: 48, // w-12
              height: 48, // h-12
              child: Center(
                child: Icon(
                  Icons.skip_next_rounded,
                  size: 32,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Repeat Mode (Repeat 1)
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {},
            child: const SizedBox(
              width: 40, // w-10
              height: 40, // h-10
              child: Center(
                child: Icon(
                  Icons.repeat_one_rounded,
                  size: 22,
                  color: DundaColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighUtilityActionStrip() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 12, // px-space-md
        right: 12,
        top: 24, // mt-space-xl
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16), // rounded-2xl
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(8), // p-space-sm
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh.withValues(alpha: 0.70),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                // 1. Offline Cached State
                Expanded(
                  child: _UtilityActionTile(
                    icon: Icons.check_circle_rounded,
                    circleBg: DundaColors.primaryContainer.withValues(alpha: 0.15),
                    iconColor: DundaColors.primaryContainer,
                    title: 'Downloaded',
                    titleColor: DundaColors.onSurface,
                    subtitle: '4.2 MB saved',
                    subtitleColor: DundaColors.primary,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 4), // gap-space-xs

                // 2. Mobile Money Artist Tip (#momoTipBtn)
                Expanded(
                  child: AnimatedScale(
                    scale: _isTipScaling ? 1.10 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: _UtilityActionTile(
                      icon: Icons.volunteer_activism_rounded,
                      circleBg:
                          DundaColors.secondaryContainer.withValues(alpha: 0.20),
                      iconColor: DundaColors.secondaryContainer,
                      hasOrangeCircleGlow: true,
                      title: 'Boost Artist',
                      titleColor: DundaColors.secondary,
                      isTitleBold: true,
                      subtitle: 'MoMo Tip',
                      subtitleColor: DundaColors.secondaryFixed,
                      onTap: _triggerMomoTipBounce,
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // 3. WhatsApp Status / Social Lyric Graphic
                Expanded(
                  child: _UtilityActionTile(
                    icon: Icons.format_quote_rounded,
                    circleBg: DundaColors.surfaceContainerHighest,
                    iconColor: DundaColors.onSurface,
                    title: 'Share Lyric',
                    titleColor: DundaColors.onSurface,
                    subtitle: 'Status Card',
                    subtitleColor: DundaColors.onSurfaceVariant,
                    onTap: () {
                      Navigator.of(context).pushNamed('/share-lyric');
                    },
                  ),
                ),
                const SizedBox(width: 4),

                // 4. Add to Playlist
                Expanded(
                  child: _UtilityActionTile(
                    icon: Icons.playlist_add_rounded,
                    circleBg: DundaColors.surfaceContainerHighest,
                    iconColor: DundaColors.onSurface,
                    title: 'Save Track',
                    titleColor: DundaColors.onSurface,
                    subtitle: '+ Playlist',
                    subtitleColor: DundaColors.onSurfaceVariant,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeUpLyricsAndTipDrawer() {
    return Container(
      margin: const EdgeInsets.only(
        left: 8, // mx-space-sm
        right: 8,
        top: 16, // mt-space-lg
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24), // rounded-t-3xl
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle (py-space-sm = 8px)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Container(
                width: 48, // w-12
                height: 4, // h-1
                decoration: BoxDecoration(
                  color: DundaColors.outlineVariant.withValues(alpha: 0.60),
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),

          // Drawer Tabs (px-space-lg gap-space-md pb-space-sm)
          Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 8,
            ),
            child: Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Live Lyrics',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.primary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Container(
                      width: 8, // w-2
                      height: 8, // h-2
                      decoration: const BoxDecoration(
                        color: DundaColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12), // gap-space-md
                Expanded(
                  child: Text(
                    'Up Next (Queue · 14)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          // Active Karaoke Lyrics Highlight Snippet (px-space-lg py-space-sm)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Natotela sana mukwai, wandekela nalila...',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant.withValues(alpha: 0.60),
                  ),
                ),
                const SizedBox(height: 4), // gap-space-xs

                // Current Live Karaoke Line
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12), // rounded-xl
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 6, // w-1.5
                        child: Container(
                          color: DundaColors.primaryContainer,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12), // p-space-md
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"Nkosa nga naba na iwe, munsungilile..."',
                              style: DundaTypography.headlineMd(
                                color: DundaColors.onSurface,
                              ).copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4), // mt-1
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.mic_rounded,
                                  size: 14,
                                  color: DundaColors.primary,
                                ),
                                const SizedBox(width: 4), // gap-1
                                Text(
                                  'Yo Maps • Verse 2',
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.primary,
                                  ).copyWith(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4), // gap-space-xs
                Text(
                  'Chililila chandi chimoneke kuli banono...',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant.withValues(alpha: 0.60),
                  ),
                ),
              ],
            ),
          ),

          // Mobile Money Quick Tip Drawer Preview
          Container(
            margin: const EdgeInsets.all(12), // mx-space-md my-space-md
            padding: const EdgeInsets.all(12), // p-space-md
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16), // rounded-2xl
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            size: 20,
                            color: DundaColors.secondary,
                          ),
                          const SizedBox(width: 4), // gap-space-xs
                          Flexible(
                            child: Text(
                              'Tip Yo Maps Directly',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.titleSm(
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'MTN / Airtel MoMo',
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8), // gap-space-sm

                // Quick Preset Amounts (grid-cols-4 gap-space-xs)
                const Row(
                  children: [
                    Expanded(
                      child: _TipAmountPresetButton(
                        label: 'K5',
                        isActive: false,
                      ),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: _TipAmountPresetButton(
                        label: 'K10',
                        isActive: true,
                      ),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: _TipAmountPresetButton(
                        label: 'K20',
                        isActive: false,
                      ),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: _TipAmountPresetButton(
                        label: 'Custom',
                        isActive: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8), // gap-space-sm

                // Footer
                Padding(
                  padding: const EdgeInsets.only(top: 4), // pt-space-xs
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 13,
                              color: DundaColors.primary,
                            ),
                            const SizedBox(width: 4), // gap-1
                            Flexible(
                              child: Text(
                                '100% Goes to Artist',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ).copyWith(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'No Extra Fees',
                        style: DundaTypography.bodySm(
                          color: DundaColors.secondary,
                        ).copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44, // w-11
          height: 44, // h-11
          child: Center(
            child: Icon(
              widget.icon,
              size: widget.size,
              color: _isHovered
                  ? DundaColors.onSurface
                  : DundaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveColorPillButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ActiveColorPillButton({
    required this.child,
    required this.onTap,
  });

  @override
  State<_ActiveColorPillButton> createState() => _ActiveColorPillButtonState();
}

class _ActiveColorPillButtonState extends State<_ActiveColorPillButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 32, // h-8
          padding: const EdgeInsets.symmetric(horizontal: 8), // px-space-sm
          decoration: BoxDecoration(
            color: _isPressed
                ? DundaColors.surfaceContainerHighest
                : DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}

class _UtilityActionTile extends StatefulWidget {
  final IconData icon;
  final Color circleBg;
  final Color iconColor;
  final bool hasOrangeCircleGlow;
  final String title;
  final Color titleColor;
  final bool isTitleBold;
  final String subtitle;
  final Color subtitleColor;
  final VoidCallback onTap;

  const _UtilityActionTile({
    required this.icon,
    required this.circleBg,
    required this.iconColor,
    this.hasOrangeCircleGlow = false,
    required this.title,
    required this.titleColor,
    this.isTitleBold = false,
    required this.subtitle,
    required this.subtitleColor,
    required this.onTap,
  });

  @override
  State<_UtilityActionTile> createState() => _UtilityActionTileState();
}

class _UtilityActionTileState extends State<_UtilityActionTile> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(4), // p-space-xs
          decoration: BoxDecoration(
            color: _isPressed
                ? DundaColors.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: (_isHovered && widget.hasOrangeCircleGlow) ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  width: 36, // w-9
                  height: 36, // h-9
                  decoration: BoxDecoration(
                    color: widget.circleBg,
                    shape: BoxShape.circle,
                    boxShadow: widget.hasOrangeCircleGlow
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFD6C00)
                                  .withValues(alpha: 0.30),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    widget.icon,
                    size: 20,
                    color: widget.iconColor,
                  ),
                ),
              ),
              const SizedBox(height: 4), // mt-1
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: widget.titleColor,
                  fontWeight:
                      widget.isTitleBold ? FontWeight.w700 : FontWeight.w700,
                ),
              ),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodySm(
                  color: widget.subtitleColor,
                ).copyWith(
                  fontSize: 10,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipAmountPresetButton extends StatefulWidget {
  final String label;
  final bool isActive;

  const _TipAmountPresetButton({
    required this.label,
    required this.isActive,
  });

  @override
  State<_TipAmountPresetButton> createState() => _TipAmountPresetButtonState();
}

class _TipAmountPresetButtonState extends State<_TipAmountPresetButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool highlight = widget.isActive || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: () {
          final parsed =
              int.tryParse(widget.label.replaceAll(RegExp(r'[^0-9]'), '')) ??
                  10;
          DundaStateController.instance.sendArtistMoMoTip(parsed);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 4), // py-space-xs
          decoration: BoxDecoration(
            color: highlight
                ? DundaColors.secondaryContainer
                : DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
            boxShadow: widget.isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: DundaTypography.labelMd(
              color: highlight
                  ? DundaColors.onSecondary
                  : DundaColors.onSurface,
              fontWeight:
                  widget.isActive ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
