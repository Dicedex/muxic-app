import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/album_detail_screen.dart';
import 'screens/artist_portal/artist_portal_events_screen.dart';
import 'screens/artist_portal/artist_portal_fans_screen.dart';
import 'screens/artist_portal/artist_portal_hub_screen.dart';
import 'screens/artist_portal/artist_portal_payout_screen.dart';
import 'screens/artist_portal/artist_portal_settings_team_screen.dart';
import 'screens/artist_portal/artist_portal_upload_screen.dart';
import 'screens/artist_profile_screen.dart';
import 'screens/commute_step2_screen.dart';
import 'screens/creator_catalog_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/legal_screens.dart';
import 'screens/library_albums_screen.dart';
import 'screens/library_artists_screen.dart';
import 'screens/library_playlists_screen.dart';
import 'screens/library_podcasts_screen.dart';
import 'screens/library_radio_screen.dart';
import 'screens/library_screen.dart';
import 'screens/library_songs_screen.dart';
import 'screens/login_screen.dart';
import 'screens/music_player_screen.dart';
import 'screens/playlist_detail_screen.dart';
import 'screens/podcast_player_screen.dart';
import 'screens/podcast_screen.dart';
import 'screens/podcast_show_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/radio_screen.dart';
import 'screens/radio_station_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/soundscape_step1_screen.dart';
import 'screens/subscription_screen.dart';
import 'screens/verify_otp_screen.dart';
import 'screens/vibe_step3_screen.dart';
import 'state/dunda_state_controller.dart';
import 'widgets/dunda_motion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: DundaDarkColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DundaApp());
}

/// Crisp High-Contrast Light Mode Tokens (Dunda Brand #E9E900 & #3B28CC):
/// Background #F4F4F0, Card/Surface #FFFFFF, Primary #E9E900, Secondary #3B28CC,
/// Primary Text #121212, Secondary Text #4A4A52, Border #E4E4DD.
class DundaLightColors {
  static const Color primary = Color(0xFFE9E900);
  static const Color onPrimary = Color(0xFF121212);
  static const Color secondary = Color(0xFF3B28CC);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF4F4F0);
  static const Color surface = Color(0xFFF4F4F0);
  static const Color onSurface = Color(0xFF121212);
  static const Color onSurfaceVariant = Color(0xFF4A4A52);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFAFAFA);
  static const Color surfaceContainer = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFFFFFFF);
  static const Color surfaceContainerHighest = Color(0xFFEAEAE4);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFE4E4DD);
  static const Color surfaceVariant = Color(0xFFEAEAE4);
  static const Color primaryContainer = Color(0xFFEDEBFD);
  static const Color secondaryContainer = Color(0xFF3B28CC);
  static const Color outline = Color(0xFF6E7781);
  static const Color outlineVariant = Color(0xFFE4E4DD);
}

/// Unified Dark Mode Tokens — exact dark counterpart of DundaLightColors:
/// Same Royal Indigo (#5B48E8) secondary & Electric Yellow (#E9E900) primary,
/// with balanced obsidian-slate surfaces (#121214 / #1B1B1F / #242429).
class DundaDarkColors {
  static const Color primary = Color(0xFFE9E900);
  static const Color onPrimary = Color(0xFF121212);
  static const Color secondary = Color(0xFF5B48E8);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color background = Color(0xFF121214);
  static const Color surface = Color(0xFF121214);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceVariant = Color(0xFFB3B3BE);
  static const Color surfaceContainerLowest = Color(0xFF0C0C0E);
  static const Color surfaceContainerLow = Color(0xFF17171A);
  static const Color surfaceContainer = Color(0xFF1B1B1F);
  static const Color surfaceContainerHigh = Color(0xFF242429);
  static const Color surfaceContainerHighest = Color(0xFF2D2D34);
  static const Color surfaceBright = Color(0xFF35353D);
  static const Color surfaceDim = Color(0xFF28282F);
  static const Color surfaceVariant = Color(0xFF242429);
  static const Color primaryContainer = Color(0xFF241F48);
  static const Color secondaryContainer = Color(0xFF3B28CC);
  static const Color outline = Color(0xFF5E5E6B);
  static const Color outlineVariant = Color(0xFF2C2C34);
}

/// Reactive theme token resolver that adapts between Spotify Obsidian Dark Mode
/// and Crisp Light Mode while preserving Dunda's #E9E900 & #3B28CC brand palette.
class DundaColors {
  static bool isDark = true;

  static Color get onSecondary =>
      isDark ? DundaDarkColors.onSecondary : DundaLightColors.onSecondary;
  static const Color tertiaryFixed = Color(0xFFE9E900);
  static const Color surfaceTint = Color(0xFFE9E900);
  static Color get background =>
      isDark ? DundaDarkColors.background : DundaLightColors.background;
  static Color get inverseOnSurface =>
      isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF);
  static const Color primary = Color(0xFFE9E900);
  static Color get onSurfaceVariant => isDark
      ? DundaDarkColors.onSurfaceVariant
      : DundaLightColors.onSurfaceVariant;
  static const Color secondaryFixedDim = Color(0xFF2D1FA3);
  static const Color primaryFixed = Color(0xFFE9E900);
  static Color get surfaceContainer => isDark
      ? DundaDarkColors.surfaceContainer
      : DundaLightColors.surfaceContainer;
  static const Color onSecondaryFixed = Color(0xFFFFFFFF);
  static const Color onError = Color(0xFFFFFFFF);
  static Color get secondary =>
      isDark ? DundaDarkColors.secondary : DundaLightColors.secondary;
  static Color get onBackground =>
      isDark ? DundaDarkColors.onSurface : DundaLightColors.onSurface;
  static Color get outlineVariant =>
      isDark ? DundaDarkColors.outlineVariant : DundaLightColors.outlineVariant;
  static const Color onTertiary = Color(0xFF121212);
  static Color get surfaceContainerHigh => isDark
      ? DundaDarkColors.surfaceContainerHigh
      : DundaLightColors.surfaceContainerHigh;
  static const Color primaryFixedDim = Color(0xFFCFCF00);
  static Color get onSecondaryFixedVariant =>
      isDark ? const Color(0xFF262245) : const Color(0xFFEDEBFD);
  static Color get inverseSurface =>
      isDark ? const Color(0xFFFFFFFF) : const Color(0xFF121212);
  static Color get surfaceDim =>
      isDark ? DundaDarkColors.surfaceDim : DundaLightColors.surfaceDim;
  static const Color onSecondaryContainer = Color(0xFFFFFFFF);
  static Color get surfaceContainerLow => isDark
      ? DundaDarkColors.surfaceContainerLow
      : DundaLightColors.surfaceContainerLow;
  static Color get secondaryContainer => isDark
      ? DundaDarkColors.secondaryContainer
      : DundaLightColors.secondaryContainer;
  static Color get surfaceVariant =>
      isDark ? DundaDarkColors.surfaceVariant : DundaLightColors.surfaceVariant;
  static const Color error = Color(0xFFF15E6C);
  static const Color inversePrimary = Color(0xFF6B6B00);
  static Color get surfaceBright =>
      isDark ? DundaDarkColors.surfaceBright : DundaLightColors.surfaceBright;
  static Color get tertiary =>
      isDark ? const Color(0xFFFFFFFF) : const Color(0xFF121212);
  static const Color onTertiaryFixed = Color(0xFF121212);
  static const Color onTertiaryContainer = Color(0xFFE9E900);
  static const Color onPrimary = Color(0xFF121212);
  static const Color onTertiaryFixedVariant = Color(0xFF121212);
  static Color get surfaceContainerLowest => isDark
      ? DundaDarkColors.surfaceContainerLowest
      : DundaLightColors.surfaceContainerLowest;
  static Color get tertiaryContainer =>
      isDark ? const Color(0xFF262245) : const Color(0xFFEDEBFD);
  static Color get onSurface =>
      isDark ? DundaDarkColors.onSurface : DundaLightColors.onSurface;
  static const Color onPrimaryFixed = Color(0xFF121212);
  static Color get errorContainer =>
      isDark ? const Color(0xFF3B1419) : const Color(0xFFFDECEC);
  static const Color secondaryFixed = Color(0xFF3B28CC);
  static Color get primaryContainer => isDark
      ? DundaDarkColors.primaryContainer
      : DundaLightColors.primaryContainer;
  static Color get surface =>
      isDark ? DundaDarkColors.surface : DundaLightColors.surface;
  static Color get onErrorContainer =>
      isDark ? const Color(0xFFFFB4AB) : const Color(0xFF690005);
  static const Color onPrimaryFixedVariant = Color(0xFF121212);
  static const Color onPrimaryContainer = Color(0xFFE9E900);
  static const Color tertiaryFixedDim = Color(0xFFCFCF00);
  static Color get outline =>
      isDark ? DundaDarkColors.outline : DundaLightColors.outline;
  static Color get surfaceContainerHighest => isDark
      ? DundaDarkColors.surfaceContainerHighest
      : DundaLightColors.surfaceContainerHighest;
}

/// Adaptive theme palette helper resolving Light or Spotify Dark tokens
/// dynamically from the active [BuildContext] brightness.
class DundaPalette {
  final bool isDark;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color cardSubtle;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color accent;
  final Color accentSoft;
  final Color primary;
  final Color onPrimary;
  final Color border;
  final Color glassSurface;

  const DundaPalette._({
    required this.isDark,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.cardSubtle,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.accent,
    required this.accentSoft,
    required this.primary,
    required this.onPrimary,
    required this.border,
    required this.glassSurface,
  });

  static const DundaPalette light = DundaPalette._(
    isDark: false,
    surface: DundaLightColors.surface,
    card: DundaLightColors.surfaceContainer,
    cardElevated: DundaLightColors.surfaceContainerHigh,
    cardSubtle: DundaLightColors.surfaceContainerHighest,
    onSurface: DundaLightColors.onSurface,
    onSurfaceVariant: DundaLightColors.onSurfaceVariant,
    accent: DundaLightColors.secondary,
    accentSoft: DundaLightColors.primaryContainer,
    primary: DundaLightColors.primary,
    onPrimary: DundaLightColors.onPrimary,
    border: DundaLightColors.outlineVariant,
    glassSurface: Color(0xEEFFFFFF),
  );

  static const DundaPalette dark = DundaPalette._(
    isDark: true,
    surface: DundaDarkColors.surface,
    card: DundaDarkColors.surfaceContainer,
    cardElevated: DundaDarkColors.surfaceContainerHigh,
    cardSubtle: DundaDarkColors.surfaceContainerHighest,
    onSurface: DundaDarkColors.onSurface,
    onSurfaceVariant: DundaDarkColors.onSurfaceVariant,
    accent: DundaDarkColors.secondary,
    accentSoft: DundaDarkColors.primaryContainer,
    primary: DundaDarkColors.primary,
    onPrimary: DundaDarkColors.onPrimary,
    border: DundaDarkColors.outlineVariant,
    glassSurface: Color(0xEB121214),
  );

  static DundaPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  List<BoxShadow> get highShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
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
    return AnimatedBuilder(
      animation: DundaStateController.instance,
      builder: (context, _) {
        final mode = DundaStateController.instance.themeMode;
        final isDark = mode == ThemeMode.dark ||
            (mode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);
        DundaColors.isDark = isDark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor:
                isDark ? DundaDarkColors.surface : DundaLightColors.surface,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
          ),
          child: MaterialApp(
            title: 'Dunda',
            debugShowCheckedModeBanner: false,
            theme: buildDundaTheme(),
            darkTheme: buildDundaDarkTheme(),
            themeMode: mode,
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              return _ThemeRefreshBoundary(
                isDark: isDark,
                child: child,
              );
            },
            home: const DundaHomeScreen(),
      routes: {
        '/home': (context) => const DundaHomeScreen(),
        '/explore': (context) => const DundaExploreScreen(),
        '/library': (context) => const DundaLibraryScreen(),
        '/library-songs': (context) => const DundaLibrarySongsScreen(),
        '/library-albums': (context) => const DundaLibraryAlbumsScreen(),
        '/album': (context) =>
            DundaAlbumDetailScreen(album: DundaAlbumData.catalog.first),
        '/library-artists': (context) => const DundaLibraryArtistsScreen(),
        '/library-playlists': (context) => const DundaLibraryPlaylistsScreen(),
        '/library-podcasts': (context) => const DundaLibraryPodcastsScreen(),
        '/library-radio': (context) => const DundaLibraryRadioScreen(),
        '/playlist': (context) =>
            DundaPlaylistDetailScreen(playlist: DundaPlaylistData.catalog.first),
        '/profile': (context) => const DundaProfileScreen(),
        '/edit-profile': (context) => const DundaEditProfileScreen(),
        '/subscription': (context) => const DundaSubscriptionScreen(),
        '/creator-catalog': (context) =>
            const DundaCreatorCatalogScreen(title: 'Creator Catalog'),
        '/artist': (context) => const DundaArtistProfileScreen(),
        '/artist-portal': (context) => const DundaArtistPortalScreen(),
        '/artist-portal/upload': (context) =>
            const DundaArtistUploadReleaseScreen(),
        '/artist-portal/payout': (context) =>
            const DundaArtistPayoutScreen(),
        '/artist-portal/events': (context) =>
            const DundaArtistEventsScreen(),
        '/artist-portal/fans': (context) =>
            const DundaArtistFanInboxScreen(),
        '/artist-portal/settings': (context) =>
            const DundaArtistPortalSettingsScreen(),
        '/artist-portal/team': (context) => const DundaArtistTeamScreen(),
        '/settings': (context) => const DundaSettingsScreen(),
        '/privacy-policy': (context) => const DundaPrivacyPolicyScreen(),
        '/terms-of-service': (context) => const DundaTermsOfServiceScreen(),
        '/music-rights': (context) => const DundaMusicRightsScreen(),
        '/forgot-password': (context) => const DundaForgotPasswordScreen(),
        '/login': (context) => const DundaLoginScreen(),
        '/signup': (context) => const DundaSignupScreen(),
        '/verify-otp': (context) => const DundaVerifyOtpScreen(),
        '/onboarding-step1': (context) => const DundaSoundscapeStep1Screen(),
        '/onboarding-step2': (context) => const DundaCommuteStep2Screen(),
        '/onboarding-step3': (context) => const DundaVibeStep3Screen(),
        '/radio': (context) => const DundaRadioScreen(),
        '/podcasts': (context) => const DundaPodcastScreen(),
        '/podcast-show': (context) => const DundaPodcastShowScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/player':
            return DundaMusicPlayerScreen.buildRoute();
          case '/radio-station':
            return DundaRadioStationScreen.buildRoute();
          case '/podcast-player':
            return DundaPodcastPlayerScreen.buildRoute();
          default:
            return null;
        }
      },
          ),
        );
      },
    );
  }
}

/// Rebuilds mounted descendant elements in-place when [isDark] toggles so
/// widgets reading [DundaColors] refresh immediately without recreating the
/// [Navigator] or resetting the user back to the home screen.
class _ThemeRefreshBoundary extends StatefulWidget {
  final bool isDark;
  final Widget child;

  const _ThemeRefreshBoundary({
    required this.isDark,
    required this.child,
  });

  @override
  State<_ThemeRefreshBoundary> createState() => _ThemeRefreshBoundaryState();
}

class _ThemeRefreshBoundaryState extends State<_ThemeRefreshBoundary> {
  @override
  void didUpdateWidget(covariant _ThemeRefreshBoundary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDark != widget.isDark) {
      void rebuildSubtree(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuildSubtree);
      }

      (context as Element).visitChildren(rebuildSubtree);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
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

