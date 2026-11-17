import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/artist_profile_screen.dart';
import 'screens/commute_step2_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/login_screen.dart';
import 'screens/music_player_screen.dart';
import 'screens/now_playing_studio_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/share_lyric_card_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/soundscape_step1_screen.dart';
import 'screens/verify_otp_screen.dart';
import 'screens/vibe_step3_screen.dart';
import 'widgets/dunda_motion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: DundaColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DundaApp());
}

/// Exact color palette mapped from the Tailwind configuration.
class DundaColors {
  static const Color onSecondary = Color(0xFF562000);
  static const Color tertiaryFixed = Color(0xFFFFDAD5);
  static const Color surfaceTint = Color(0xFF00E475);
  static const Color background = Color(0xFF111317);
  static const Color inverseOnSurface = Color(0xFF2F3034);
  static const Color primary = Color(0xFF75FF9E);
  static const Color onSurfaceVariant = Color(0xFFBACBB9);
  static const Color secondaryFixedDim = Color(0xFFFFB692);
  static const Color primaryFixed = Color(0xFF62FF96);
  static const Color surfaceContainer = Color(0xFF1E2023);
  static const Color onSecondaryFixed = Color(0xFF341100);
  static const Color onError = Color(0xFF690005);
  static const Color secondary = Color(0xFFFFB692);
  static const Color onBackground = Color(0xFFE2E2E6);
  static const Color outlineVariant = Color(0xFF3B4A3D);
  static const Color onTertiary = Color(0xFF690003);
  static const Color surfaceContainerHigh = Color(0xFF282A2D);
  static const Color primaryFixedDim = Color(0xFF00E475);
  static const Color onSecondaryFixedVariant = Color(0xFF7A3000);
  static const Color inverseSurface = Color(0xFFE2E2E6);
  static const Color surfaceDim = Color(0xFF111317);
  static const Color onSecondaryContainer = Color(0xFF562000);
  static const Color surfaceContainerLow = Color(0xFF1A1C1F);
  static const Color secondaryContainer = Color(0xFFFD6C00);
  static const Color surfaceVariant = Color(0xFF333538);
  static const Color error = Color(0xFFFFB4AB);
  static const Color inversePrimary = Color(0xFF006D35);
  static const Color surfaceBright = Color(0xFF37393D);
  static const Color tertiary = Color(0xFFFFDCD8);
  static const Color onTertiaryFixed = Color(0xFF410001);
  static const Color onTertiaryContainer = Color(0xFFAC0008);
  static const Color onPrimary = Color(0xFF003918);
  static const Color onTertiaryFixedVariant = Color(0xFF930005);
  static const Color surfaceContainerLowest = Color(0xFF0C0E11);
  static const Color tertiaryContainer = Color(0xFFFFB6AC);
  static const Color onSurface = Color(0xFFE2E2E6);
  static const Color onPrimaryFixed = Color(0xFF00210B);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color secondaryFixed = Color(0xFFFFDBCB);
  static const Color primaryContainer = Color(0xFF00E676);
  static const Color surface = Color(0xFF111317);
  static const Color onErrorContainer = Color(0xFFFFDAD6);
  static const Color onPrimaryFixedVariant = Color(0xFF005226);
  static const Color onPrimaryContainer = Color(0xFF00612E);
  static const Color tertiaryFixedDim = Color(0xFFFFB4AA);
  static const Color outline = Color(0xFF859585);
  static const Color surfaceContainerHighest = Color(0xFF333538);
}

/// Exact typography tokens mapped from the Tailwind configuration.
class DundaTypography {
  static TextStyle displayLgMobile({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        height: 38 / 32,
        letterSpacing: -0.02 * 32,
        fontWeight: FontWeight.w700,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle labelFreq({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 20,
        height: 24 / 20,
        letterSpacing: 0.05 * 20,
        fontWeight: FontWeight.w700,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle headlineXl({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.025 * 28, // tracking-tight on headline-xl
        fontWeight: FontWeight.w700,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 22,
        height: 28 / 22,
        letterSpacing: -0.01 * 22,
        fontWeight: FontWeight.w600,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        height: 24 / 18,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle titleSm({Color? color, FontWeight? fontWeight}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle bodyLg({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle bodySm({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.01 * 12,
        fontWeight: FontWeight.w400,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle labelMd({
    Color? color,
    FontWeight? fontWeight,
    double? height,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 12,
        height: height ?? (16 / 12),
        letterSpacing: 0.04 * 12,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: color ?? DundaColors.onSurface,
      );

  static TextStyle labelSm({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 10,
        height: height ?? (14 / 10),
        letterSpacing: letterSpacing ?? (0.08 * 10),
        fontWeight: fontWeight ?? FontWeight.w700,
        color: color ?? DundaColors.onSurface,
      );
}

class DundaApp extends StatelessWidget {
  const DundaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dunda',
      debugShowCheckedModeBanner: false,
      theme: buildDundaTheme(),
      home: const DundaVibePickerScreen(),
      routes: {
        '/onboarding': (context) => const DundaVibePickerScreen(),
        '/home': (context) => const DundaHomeScreen(),
        '/explore': (context) => const DundaExploreScreen(),
        '/library': (context) => const DundaLibraryScreen(),
        '/profile': (context) => const DundaProfileScreen(),
        '/artist': (context) => const DundaArtistProfileScreen(),
        '/share-lyric': (context) => const DundaShareLyricCardScreen(),
        '/settings': (context) => const DundaSettingsScreen(),
        '/privacy-policy': (context) => const DundaPrivacyPolicyScreen(),
        '/forgot-password': (context) => const DundaForgotPasswordScreen(),
        '/login': (context) => const DundaLoginScreen(),
        '/signup': (context) => const DundaSignupScreen(),
        '/verify-otp': (context) => const DundaVerifyOtpScreen(),
        '/onboarding-step1': (context) => const DundaSoundscapeStep1Screen(),
        '/onboarding-step2': (context) => const DundaCommuteStep2Screen(),
        '/onboarding-step3': (context) => const DundaVibeStep3Screen(),
        '/studio': (context) => const DundaNowPlayingStudioScreen(),
        '/player': (context) => const DundaMusicPlayerScreen(),
      },
    );
  }
}

enum _BubbleLayoutType {
  circle,
  pill,
}

class _VibeBubbleModel {
  final String id;
  final String title;
  final String? subtitle;
  final _BubbleLayoutType layoutType;
  final double? width;
  final double? height;
  final EdgeInsets? pillPadding;
  final Color defaultUnselectedBg;
  final Color titleColor;
  final FontWeight titleWeight;
  final bool useLabelMdForTitle;
  final double? titleLineHeight;
  final Color? subtitleColor;
  final bool hasDefaultShadowMd;
  final bool hasDefaultShadowSm;
  bool isSelected;
  bool isInitialAmberStyle;

  _VibeBubbleModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.layoutType = _BubbleLayoutType.circle,
    this.width,
    this.height,
    this.pillPadding,
    required this.defaultUnselectedBg,
    required this.titleColor,
    required this.titleWeight,
    required this.useLabelMdForTitle,
    this.titleLineHeight,
    this.subtitleColor,
    this.hasDefaultShadowMd = false,
    this.hasDefaultShadowSm = false,
    required this.isSelected,
    this.isInitialAmberStyle = false,
  });
}

class DundaVibePickerScreen extends StatefulWidget {
  const DundaVibePickerScreen({super.key});

  @override
  State<DundaVibePickerScreen> createState() => _DundaVibePickerScreenState();
}

class _DundaVibePickerScreenState extends State<DundaVibePickerScreen> {
  late final List<_VibeBubbleModel> _bubbles;
  int _selectedCount = 2;
  String _primaryBtnText = 'Build My Feed';
  bool _isGuestHovered = false;

  @override
  void initState() {
    super.initState();
    _bubbles = [
      // Bubble 1: Zed Beats (Selected Emerald - Large Focus)
      _VibeBubbleModel(
        id: 'zed_beats',
        title: 'Zed Beats',
        subtitle: 'Heavy Bass',
        width: 112, // w-28
        height: 112, // h-28
        defaultUnselectedBg: DundaColors.surfaceContainerHigh,
        titleColor: DundaColors.primary,
        titleWeight: FontWeight.w700,
        useLabelMdForTitle: true,
        titleLineHeight: 1.25, // leading-tight
        subtitleColor: DundaColors.primary.withValues(alpha: 0.8),
        isSelected: true,
      ),
      // Bubble 2: Afrobeats (Selected Amber - Mid Focus)
      _VibeBubbleModel(
        id: 'afrobeats',
        title: 'Afrobeats',
        subtitle: 'Global Heat',
        width: 96, // w-24
        height: 96, // h-24
        defaultUnselectedBg: DundaColors.surfaceContainerHigh,
        titleColor: DundaColors.secondary,
        titleWeight: FontWeight.w700,
        useLabelMdForTitle: true,
        titleLineHeight: 1.25, // leading-tight
        subtitleColor: DundaColors.secondary.withValues(alpha: 0.8),
        isSelected: true,
        isInitialAmberStyle: true,
      ),
      // Bubble 3: Amapiano (Default Medium)
      _VibeBubbleModel(
        id: 'amapiano',
        title: 'Amapiano',
        subtitle: 'Log Drum',
        width: 96, // w-24
        height: 96, // h-24
        defaultUnselectedBg: DundaColors.surfaceContainerHigh,
        titleColor: DundaColors.onSurface,
        titleWeight: FontWeight.w600,
        useLabelMdForTitle: true,
        subtitleColor: DundaColors.onSurfaceVariant,
        hasDefaultShadowMd: true,
        isSelected: false,
      ),
      // Bubble 4: Lusaka Vibes (Default Large)
      _VibeBubbleModel(
        id: 'lusaka_vibes',
        title: 'Lusaka\nVibes',
        subtitle: 'Local Live',
        width: 96, // w-24
        height: 96, // h-24
        defaultUnselectedBg: DundaColors.surfaceContainerHigh,
        titleColor: DundaColors.onSurface,
        titleWeight: FontWeight.w600,
        useLabelMdForTitle: true,
        titleLineHeight: 1.25, // leading-tight
        subtitleColor: DundaColors.onSurfaceVariant,
        hasDefaultShadowMd: true,
        isSelected: false,
      ),
      // Bubble 5: Copperbelt Hits (Default Medium)
      _VibeBubbleModel(
        id: 'copperbelt_hits',
        title: 'Copperbelt\nHits',
        width: 80, // w-20
        height: 80, // h-20
        defaultUnselectedBg: DundaColors.surfaceContainer,
        titleColor: DundaColors.onSurface,
        titleWeight: FontWeight.w600,
        useLabelMdForTitle: false,
        titleLineHeight: 1.25, // leading-tight
        hasDefaultShadowSm: true,
        isSelected: false,
      ),
      // Bubble 6: Gospel Uplift (Default Small)
      _VibeBubbleModel(
        id: 'gospel_uplift',
        title: 'Gospel\nUplift',
        width: 64, // w-16
        height: 64, // h-16
        defaultUnselectedBg: DundaColors.surfaceContainer,
        titleColor: DundaColors.onSurfaceVariant,
        titleWeight: FontWeight.w500,
        useLabelMdForTitle: false,
        titleLineHeight: 12 / 10, // leading-3 (12px) on 10px text
        isSelected: false,
      ),
      // Bubble 7: Hip-Hop & Drill (Default Small)
      _VibeBubbleModel(
        id: 'drill_rap',
        title: 'Drill &\nRap',
        width: 64, // w-16
        height: 64, // h-16
        defaultUnselectedBg: DundaColors.surfaceContainer,
        titleColor: DundaColors.onSurfaceVariant,
        titleWeight: FontWeight.w500,
        useLabelMdForTitle: false,
        titleLineHeight: 12 / 10, // leading-3 (12px) on 10px text
        isSelected: false,
      ),
      // Bubble 8: R&B Smooth (Pill Float)
      _VibeBubbleModel(
        id: 'rnb_smooth',
        title: 'R&B Smooth',
        layoutType: _BubbleLayoutType.pill,
        pillPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 8), // px-3 py-2
        defaultUnselectedBg: DundaColors.surfaceContainer,
        titleColor: DundaColors.onSurfaceVariant,
        titleWeight: FontWeight.w500,
        useLabelMdForTitle: false,
        isSelected: false,
      ),
      // Bubble 9: Global Top Hits (Small Pill)
      _VibeBubbleModel(
        id: 'global_50',
        title: 'Global 50',
        layoutType: _BubbleLayoutType.pill,
        pillPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 6), // px-3 py-1.5
        defaultUnselectedBg: DundaColors.surfaceContainer,
        titleColor: DundaColors.onSurfaceVariant,
        titleWeight: FontWeight.w500,
        useLabelMdForTitle: false,
        isSelected: false,
      ),
    ];
  }

  void _toggleBubble(int index) {
    setState(() {
      final bubble = _bubbles[index];
      if (bubble.isSelected) {
        bubble.isSelected = false;
        bubble.isInitialAmberStyle = false;
        _selectedCount = math.max(0, _selectedCount - 1);
      } else {
        bubble.isSelected = true;
        _selectedCount++;
      }

      if (_selectedCount > 0) {
        _primaryBtnText =
            _selectedCount >= 3 ? 'Feed Ready • Launch Dunda' : 'Build My Feed';
      } else {
        _primaryBtnText = 'Select 1 or More Vibes';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: ClipRect(
                  child: Stack(
                    children: [
                      // Glowing Ambient Soundwave Light Leaks (Behind Content)
                      // 1. -top-12 (-48px) -left-20 (-80px) w-72 (288) h-72 (288) bg-primary-fixed-dim/15 blur-3xl
                      Positioned(
                        top: -48,
                        left: -80,
                        child: IgnorePointer(
                          child: AmbientGlowOrb(
                            width: 288,
                            height: 288,
                            color: DundaColors.primaryFixedDim
                                .withValues(alpha: 0.15),
                            blurSigma: 48,
                          ),
                        ),
                      ),
                      // 2. top-48 (192px) -right-24 (-96px) w-80 (320) h-80 (320) bg-secondary-container/15 blur-3xl
                      Positioned(
                        top: 192,
                        right: -96,
                        child: IgnorePointer(
                          child: AmbientGlowOrb(
                            width: 320,
                            height: 320,
                            color: DundaColors.secondaryContainer
                                .withValues(alpha: 0.15),
                            blurSigma: 48,
                          ),
                        ),
                      ),
                      // 3. bottom-24 (96px) left-1/2 -translate-x-1/2 w-96 (384) h-40 (160) bg-primary/10 blur-2xl
                      Positioned(
                        bottom: 96,
                        left: (constraints.maxWidth - 384) / 2,
                        child: IgnorePointer(
                          child: AmbientGlowOrb(
                            width: 384,
                            height: 160,
                            color: DundaColors.primary.withValues(alpha: 0.10),
                            blurSigma: 32,
                          ),
                        ),
                      ),

                      // Decorative SVG Acoustic Waveform Ribbon
                      // top-16 (64px) inset-x-0 h-44 (176px) opacity-25
                      Positioned(
                        top: 64,
                        left: 0,
                        right: 0,
                        height: 176,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0.25,
                            child: CustomPaint(
                              painter: _AcousticWaveformPainter(
                                color: DundaColors.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Foreground Content (relative z-10 px-gutter pb-12)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16, // px-gutter (1rem = 16px)
                          right: 16,
                          bottom: 48, // pb-12 (3rem = 48px)
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Top Brand Area (mt-2 mb-4)
                            const SizedBox(height: 8),
                            _buildTopBrandArea(),
                            const SizedBox(height: 16),

                            // Data-Saver Super Badge (mb-6)
                            _buildDataSaverBadge(),
                            const SizedBox(height: 24),

                            // Vibe Picker Header & Counter (mb-3)
                            _buildVibePickerHeader(),
                            const SizedBox(height: 12),

                            // Interactive Genre Bubbles Organic Deck
                            _buildGenreBubblesDeck(),

                            // Quick Audio Flavor Snapshot Strip (mt-1)
                            const SizedBox(height: 4),
                            _buildAudioFlavorSnapshotStrip(),

                            // Primary Action Container (mt-2)
                            const SizedBox(height: 8),
                            _buildPrimaryActionContainer(),

                            // Carrier & Mobile Money Micro-Badges Bar (mt-4 pt-3)
                            const SizedBox(height: 16),
                            _buildCarrierMicroBadgesBar(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBrandArea() {
    return Column(
      children: [
        // Logo Box with Glowing Gradient Backdrop
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // -inset-1 rounded-2xl bg-gradient-to-r from-primary-fixed-dim to-secondary-container opacity-40 blur-sm
            Positioned(
              top: -4,
              bottom: -4,
              left: -4,
              right: -4,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Opacity(
                  opacity: 0.40,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16), // rounded-2xl
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          DundaColors.primaryFixedDim,
                          DundaColors.secondaryContainer,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // relative w-16 h-16 rounded-xl bg-surface-container-lowest p-2 shadow-2xl
            Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12), // rounded-xl
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 25,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.graphic_eq_rounded,
                    color: DundaColors.primary,
                    size: 32,
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // mt-3
        // DUNDA + animate-ping dot
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'DUNDA',
              style: DundaTypography.headlineXl(
                color: DundaColors.onSurface,
              ),
            ),
            const SizedBox(width: 6), // gap-1.5
            const PingDot(
              size: 8,
              color: DundaColors.primaryFixedDim,
            ),
          ],
        ),
        const SizedBox(height: 2), // mt-0.5
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            'Feel Every Beat. Live & On-Demand.',
            textAlign: TextAlign.center,
            style: DundaTypography.titleSm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSaverBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 12, vertical: 6), // px-3 py-1.5
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(9999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 16,
            color: DundaColors.primaryFixedDim,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'DATA SAVER • Save up to 70% data',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.labelSm(
                color: DundaColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVibePickerHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3-Tap Vibe Picker',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ),
                ),
                Text(
                  'Personalize your feed in seconds',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4), // px-2.5 py-1
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_selectedCount',
                  style: DundaTypography.labelMd(
                    color: DundaColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4), // gap-1
                Text(
                  '/ 3 picks',
                  style: DundaTypography.labelSm(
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

  Widget _buildGenreBubblesDeck() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final deckWidth = constraints.maxWidth;
        return Container(
          width: double.infinity,
          height: 290,
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.60),
            borderRadius: BorderRadius.circular(16), // rounded-2xl
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Subtle inner shadow effect (shadow-inner)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.25),
                        ],
                        stops: const [0.75, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // Background Ambient Frequency Radians (Concentric Dashed Circles)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.20,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(192, 192), // w-48 h-48
                            painter: _DashedCirclePainter(
                              color: DundaColors.outlineVariant,
                            ),
                          ),
                          CustomPaint(
                            size: const Size(256, 256), // w-64 h-64
                            painter: _DashedCirclePainter(
                              color: DundaColors.outlineVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bubble 1: Zed Beats (top-4 left-4 w-28 h-28)
              Positioned(
                top: 16,
                left: 16,
                child: _VibeBubbleWidget(
                  model: _bubbles[0],
                  onTap: () => _toggleBubble(0),
                ),
              ),

              // Bubble 2: Afrobeats (top-3 right-5 w-24 h-24)
              Positioned(
                top: 12,
                right: 20,
                child: _VibeBubbleWidget(
                  model: _bubbles[1],
                  onTap: () => _toggleBubble(1),
                ),
              ),

              // Bubble 3: Amapiano (top-28 left-[40%] -translate-x-1/2 w-24 h-24)
              Positioned(
                top: 112,
                left: (deckWidth * 0.40) - 48,
                child: _VibeBubbleWidget(
                  model: _bubbles[2],
                  onTap: () => _toggleBubble(2),
                ),
              ),

              // Bubble 4: Lusaka Vibes (bottom-6 right-3 w-24 h-24)
              Positioned(
                bottom: 24,
                right: 12,
                child: _VibeBubbleWidget(
                  model: _bubbles[3],
                  onTap: () => _toggleBubble(3),
                ),
              ),

              // Bubble 5: Copperbelt Hits (bottom-4 left-7 w-20 h-20)
              Positioned(
                bottom: 16,
                left: 28,
                child: _VibeBubbleWidget(
                  model: _bubbles[4],
                  onTap: () => _toggleBubble(4),
                ),
              ),

              // Bubble 6: Gospel Uplift (top-12 left-[38%] w-16 h-16)
              Positioned(
                top: 48,
                left: deckWidth * 0.38,
                child: _VibeBubbleWidget(
                  model: _bubbles[5],
                  onTap: () => _toggleBubble(5),
                ),
              ),

              // Bubble 7: Drill & Rap (bottom-20 left-[48%] w-16 h-16)
              Positioned(
                bottom: 80,
                left: deckWidth * 0.48,
                child: _VibeBubbleWidget(
                  model: _bubbles[6],
                  onTap: () => _toggleBubble(6),
                ),
              ),

              // Bubble 8: R&B Smooth (top-28 right-2)
              Positioned(
                top: 112,
                right: 8,
                child: _VibeBubbleWidget(
                  model: _bubbles[7],
                  onTap: () => _toggleBubble(7),
                ),
              ),

              // Bubble 9: Global 50 (bottom-2 left-32)
              Positioned(
                bottom: 8,
                left: 128,
                child: _VibeBubbleWidget(
                  model: _bubbles[8],
                  onTap: () => _toggleBubble(8),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAudioFlavorSnapshotStrip() {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 12), // px-2 py-3
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.equalizer_rounded,
                  size: 16,
                  color: DundaColors.secondary,
                ),
                const SizedBox(width: 8), // gap-2
                Flexible(
                  child: Text(
                    'Picking live radio & saved mixes',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'FAST',
            style: DundaTypography.labelSm(
              color: DundaColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  void _openHomeScreen() {
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
  }

  Widget _buildPrimaryActionContainer() {
    return Column(
      children: [
        // Main CTA Button (Electric Emerald #00E676 Tone)
        PressableScaleButton(
          pressedScale: 0.98,
          onTap: () {
            if (_selectedCount > 0) {
              _openHomeScreen();
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 14), // py-3.5 px-6
            decoration: BoxDecoration(
              color: DundaColors.primaryContainer,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: [
                BoxShadow(
                  color: DundaColors.primaryContainer.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_circle_filled_rounded,
                  size: 22,
                  color: DundaColors.onPrimary,
                ),
                const SizedBox(width: 10), // gap-2.5
                Flexible(
                  child: Text(
                    _primaryBtnText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10), // gap-2.5

        // Phone Number & Google Fast 1-Tap Auth
        _PhoneGoogleAuthButton(
          onTap: () {
            Navigator.of(context).pushNamed('/login');
          },
        ),

        const SizedBox(height: 14), // gap-2.5 + mt-1

        // Prominent Guest Fast-Track Mode (Zero Friction)
        Column(
          children: [
            MouseRegion(
              onEnter: (_) => setState(() => _isGuestHovered = true),
              onExit: (_) => setState(() => _isGuestHovered = false),
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _openHomeScreen,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8), // py-2 px-4
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Listen as Guest',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(
                            decoration: _isGuestHovered
                                ? TextDecoration.underline
                                : TextDecoration.none,
                            decorationColor: DundaColors.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6), // gap-1.5
                      AnimatedSlide(
                        duration: const Duration(milliseconds: 150),
                        offset: _isGuestHovered
                            ? const Offset(0.15, 0)
                            : Offset.zero,
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: DundaColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              'No signup required • 100% free streaming',
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant.withValues(alpha: 0.70),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCarrierMicroBadgesBar() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320), // max-w-xs
      child: Container(
        padding: const EdgeInsets.only(top: 12), // pt-3
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: DundaColors.outlineVariant.withValues(alpha: 0.30),
              width: 1,
            ),
          ),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Opacity(
              opacity: 0.70,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sync_lock_rounded, // wifi_protected_setup equivalent
                    size: 14,
                    color: DundaColors.primaryFixedDim,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'MTN MoMo',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: DundaColors.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
            Opacity(
              opacity: 0.70,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    size: 14,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Airtel Money',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: DundaColors.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
            Opacity(
              opacity: 0.70,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.radio_outlined,
                    size: 14,
                    color: DundaColors.tertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'FM Studio',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive Vibe Bubble Widget matching the exact HTML/JS behavior.
class _VibeBubbleWidget extends StatefulWidget {
  final _VibeBubbleModel model;
  final VoidCallback onTap;

  const _VibeBubbleWidget({
    required this.model,
    required this.onTap,
  });

  @override
  State<_VibeBubbleWidget> createState() => _VibeBubbleWidgetState();
}

class _VibeBubbleWidgetState extends State<_VibeBubbleWidget> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.model;

    // Determine background color according to the exact JS rules
    Color bgColor;
    if (m.isSelected) {
      if (m.isInitialAmberStyle) {
        bgColor = DundaColors.secondaryContainer.withValues(alpha: 0.25);
      } else {
        bgColor = DundaColors.primaryContainer.withValues(alpha: 0.20);
      }
    } else {
      bgColor = _isHovered ? DundaColors.surfaceBright : m.defaultUnselectedBg;
    }

    // Determine box shadow
    List<BoxShadow>? boxShadows;
    if (m.isSelected) {
      final shadowColor = m.isInitialAmberStyle
          ? DundaColors.secondaryContainer.withValues(alpha: 0.30)
          : DundaColors.primaryContainer.withValues(alpha: 0.30);
      boxShadows = [
        BoxShadow(
          color: shadowColor,
          blurRadius: 15,
          offset: const Offset(0, 6),
        ),
      ];
    } else if (m.hasDefaultShadowMd) {
      boxShadows = [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ];
    } else if (m.hasDefaultShadowSm) {
      boxShadows = [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ];
    }

    // Check badge when selected
    Widget? checkBadge;
    if (m.isSelected) {
      final badgeBg = m.isInitialAmberStyle
          ? DundaColors.secondaryContainer
          : DundaColors.primaryContainer;
      final badgeIconColor = m.isInitialAmberStyle
          ? DundaColors.onSecondary
          : DundaColors.onPrimary;
      checkBadge = Container(
        width: 20, // w-5
        height: 20, // h-5
        margin: m.layoutType == _BubbleLayoutType.circle
            ? const EdgeInsets.only(bottom: 4) // mb-1
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: badgeBg,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.check_rounded,
          size: 14,
          color: badgeIconColor,
        ),
      );
    }

    final titleStyle = m.useLabelMdForTitle
        ? DundaTypography.labelMd(
            color: m.titleColor,
            fontWeight: m.titleWeight,
            height: m.titleLineHeight,
          )
        : DundaTypography.labelSm(
            color: m.titleColor,
            fontWeight: m.titleWeight,
            height: m.titleLineHeight,
          );

    Widget content;
    if (m.layoutType == _BubbleLayoutType.pill) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (checkBadge != null) ...[
            checkBadge,
            const SizedBox(width: 4), // gap-1
          ],
          Text(
            m.title,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (checkBadge != null) checkBadge,
          Text(
            m.title,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
          if (m.subtitle != null) ...[
            const SizedBox(height: 2), // mt-0.5
            Text(
              m.subtitle!,
              textAlign: TextAlign.center,
              style: DundaTypography.labelSm(
                color: m.subtitleColor ?? DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      );
    }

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
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: m.width,
            height: m.height,
            padding: m.pillPadding ?? const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: boxShadows,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Phone Number & Google Fast 1-Tap Auth button with active:bg-surface-variant state.
class _PhoneGoogleAuthButton extends StatefulWidget {
  final VoidCallback onTap;

  const _PhoneGoogleAuthButton({required this.onTap});

  @override
  State<_PhoneGoogleAuthButton> createState() => _PhoneGoogleAuthButtonState();
}

class _PhoneGoogleAuthButtonState extends State<_PhoneGoogleAuthButton> {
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
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 12), // py-3 px-5
          decoration: BoxDecoration(
            color: _isPressed
                ? DundaColors.surfaceVariant
                : DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.call_outlined,
                size: 18,
                color: DundaColors.secondary,
              ),
              const SizedBox(width: 10), // gap-2.5
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: DundaColors.outline,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10), // gap-2.5
              const SizedBox(
                width: 16,
                height: 16,
                child: CustomPaint(
                  painter: _GoogleLogoPainter(),
                ),
              ),
              const SizedBox(width: 10), // gap-2.5
              Flexible(
                child: Text(
                  'Continue with Phone / Google',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.titleSm(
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
}

/// Reusable button wrapper that scales on press (e.g. active:scale-[0.98]).
class PressableScaleButton extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final VoidCallback onTap;

  const PressableScaleButton({
    super.key,
    required this.child,
    required this.pressedScale,
    required this.onTap,
  });

  @override
  State<PressableScaleButton> createState() => _PressableScaleButtonState();
}

class _PressableScaleButtonState extends State<PressableScaleButton> {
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
        child: AnimatedScale(
          scale: _isPressed ? widget.pressedScale : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Ambient blurred light leak orb.
class AmbientGlowOrb extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final double blurSigma;

  const AmbientGlowOrb({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.blurSigma,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(9999),
        ),
      ),
    );
  }
}

/// Tailwind `animate-ping` dot.
class PingDot extends StatefulWidget {
  final double size;
  final Color color;

  const PingDot({
    super.key,
    required this.size,
    required this.color,
  });

  @override
  State<PingDot> createState() => _PingDotState();
}

class _PingDotState extends State<PingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          final scale = 1.0 + t * 1.0; // scales 1 -> 2
          final opacity = (1.0 - t).clamp(0.0, 1.0);
          return Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: child,
            ),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Paints the decorative SVG acoustic waveform ribbon (`viewBox="0 0 400 120"`).
class _AcousticWaveformPainter extends CustomPainter {
  final Color color;

  _AcousticWaveformPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 400.0;
    final scaleY = size.height / 120.0;

    // Path 1: M-20 60 C 40 20, 70 100, 130 60 C 190 20, 220 95, 280 50 C 340 10, 370 85, 430 60
    // stroke-dasharray="2 6" stroke-linecap="round" stroke-width="1.5"
    final path1 = Path()
      ..moveTo(-20 * scaleX, 60 * scaleY)
      ..cubicTo(
        40 * scaleX,
        20 * scaleY,
        70 * scaleX,
        100 * scaleY,
        130 * scaleX,
        60 * scaleY,
      )
      ..cubicTo(
        190 * scaleX,
        20 * scaleY,
        220 * scaleX,
        95 * scaleY,
        280 * scaleX,
        50 * scaleY,
      )
      ..cubicTo(
        340 * scaleX,
        10 * scaleY,
        370 * scaleX,
        85 * scaleY,
        430 * scaleX,
        60 * scaleY,
      );

    final paint1 = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    _drawDashedPath(canvas, path1, paint1, dashWidth: 2.0, dashSpace: 6.0);

    // Path 2: M-10 65 C 50 15, 90 105, 150 55 C 210 10, 240 105, 300 45 C 360 -5, 380 90, 430 65
    // opacity="0.6" stroke-width="1"
    final path2 = Path()
      ..moveTo(-10 * scaleX, 65 * scaleY)
      ..cubicTo(
        50 * scaleX,
        15 * scaleY,
        90 * scaleX,
        105 * scaleY,
        150 * scaleX,
        55 * scaleY,
      )
      ..cubicTo(
        210 * scaleX,
        10 * scaleY,
        240 * scaleX,
        105 * scaleY,
        300 * scaleX,
        45 * scaleY,
      )
      ..cubicTo(
        360 * scaleX,
        -5 * scaleY,
        380 * scaleX,
        90 * scaleY,
        430 * scaleX,
        65 * scaleY,
      );

    final paint2 = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(path2, paint2);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashWidth,
    required double dashSpace,
  }) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        final extract = metric.extractPath(distance, next);
        canvas.drawPath(extract, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AcousticWaveformPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Paints a dashed circle border for the Ambient Frequency Radians.
class _DashedCirclePainter extends CustomPainter {
  final Color color;

  _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final radius = math.min(size.width, size.height) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashCount = 60;
    const dashSweep = (2 * math.pi) / (dashCount * 2);

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * 2 * dashSweep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact SVG painter for the 4-color Google logo in the Continue button.
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Red: M12 5c1.6 0 3 .6 4.1 1.7l3.1-3.1C17.3 1.8 14.8 1 12 1 7.4 1 3.5 3.6 1.6 7.4l3.7 2.8C6.2 7.1 8.9 5 12 5z
    final redPath = Path()
      ..moveTo(12, 5)
      ..cubicTo(13.6, 5, 15.0, 5.6, 16.1, 6.7)
      ..lineTo(19.2, 3.6)
      ..cubicTo(17.3, 1.8, 14.8, 1, 12, 1)
      ..cubicTo(7.4, 1, 3.5, 3.6, 1.6, 7.4)
      ..lineTo(5.3, 10.2)
      ..cubicTo(6.2, 7.1, 8.9, 5, 12, 5)
      ..close();
    canvas.drawPath(redPath, Paint()..color = const Color(0xFFEA4335));

    // Blue: M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.8-2.4 3.7l3.7 2.9c2.2-2 3.7-5 3.7-8.8z
    final bluePath = Path()
      ..moveTo(23.5, 12.3)
      ..cubicTo(23.5, 11.5, 23.4, 10.7, 23.3, 10.0)
      ..lineTo(12, 10.0)
      ..lineTo(12, 14.5)
      ..lineTo(18.5, 14.5)
      ..cubicTo(18.2, 16.0, 17.4, 17.3, 16.1, 18.2)
      ..lineTo(19.8, 21.1)
      ..cubicTo(22.0, 19.1, 23.5, 16.1, 23.5, 12.3)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = const Color(0xFF4285F4));

    // Yellow: M5.3 14.8c-.2-.7-.4-1.5-.4-2.8s.2-2.1.4-2.8L1.6 6.4C.6 8.4 0 10.6 0 12s.6 3.6 1.6 5.6l3.7-2.8z
    final yellowPath = Path()
      ..moveTo(5.3, 14.8)
      ..cubicTo(5.1, 14.1, 4.9, 13.3, 4.9, 12.0)
      ..cubicTo(4.9, 10.7, 5.1, 9.9, 5.3, 9.2)
      ..lineTo(1.6, 6.4)
      ..cubicTo(0.6, 8.4, 0, 10.6, 0, 12.0)
      ..cubicTo(0, 13.4, 0.6, 15.6, 1.6, 17.6)
      ..lineTo(5.3, 14.8)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = const Color(0xFFFBBC05));

    // Green: M12 23c3.2 0 6-1.1 8-3l-3.7-2.9c-1.1.7-2.5 1.2-4.3 1.2-3.1 0-5.8-2.1-6.7-5.2L1.6 16C3.5 19.8 7.4 23 12 23z
    final greenPath = Path()
      ..moveTo(12, 23)
      ..cubicTo(15.2, 23, 18.0, 21.9, 20.0, 20.0)
      ..lineTo(16.3, 17.1)
      ..cubicTo(15.2, 17.8, 13.8, 18.3, 12.0, 18.3)
      ..cubicTo(8.9, 18.3, 6.2, 16.2, 5.3, 13.1)
      ..lineTo(1.6, 16.0)
      ..cubicTo(3.5, 19.8, 7.4, 23, 12, 23)
      ..close();
    canvas.drawPath(greenPath, Paint()..color = const Color(0xFF34A853));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
