import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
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
  runApp(
    MaterialApp(
      title: 'Dunda — All 11 Screens Gallery Preview',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: DundaColors.surfaceContainerLowest,
      ),
      home: const DundaAllScreensGalleryPreview(),
    ),
  );
}

/// Wraps a screen in a standard 390x844 mobile viewport with Dunda dark theme
/// and route table for isolated IDE / Widget previewing.
class DundaDeviceFramePreview extends StatelessWidget {
  final String title;
  final Widget child;
  final Size deviceSize;

  const DundaDeviceFramePreview({
    super.key,
    required this.title,
    required this.child,
    this.deviceSize = const Size(390, 844),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            title,
            style: DundaTypography.labelMd(
              color: DundaColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          width: deviceSize.width,
          height: deviceSize.height,
          decoration: BoxDecoration(
            color: DundaColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: DundaColors.surfaceContainerHighest,
              width: 6,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaQuery(
            data: MediaQueryData(
              size: deviceSize,
              padding: const EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildDundaTheme(),
              home: child,
              routes: {
                '/onboarding': (_) => const DundaVibePickerScreen(),
                '/home': (_) => const DundaHomeScreen(),
                '/explore': (_) => const DundaExploreScreen(),
                '/library': (_) => const DundaLibraryScreen(),
                '/profile': (_) => const DundaProfileScreen(),
                '/artist': (_) => const DundaArtistProfileScreen(),
                '/share-lyric': (_) => const DundaShareLyricCardScreen(),
                '/settings': (_) => const DundaSettingsScreen(),
                '/privacy-policy': (_) => const DundaPrivacyPolicyScreen(),
                '/forgot-password': (_) => const DundaForgotPasswordScreen(),
                '/login': (_) => const DundaLoginScreen(),
                '/signup': (_) => const DundaSignupScreen(),
                '/verify-otp': (_) => const DundaVerifyOtpScreen(),
                '/onboarding-step1': (_) => const DundaSoundscapeStep1Screen(),
                '/onboarding-step2': (_) => const DundaCommuteStep2Screen(),
                '/onboarding-step3': (_) => const DundaVibeStep3Screen(),
                '/studio': (_) => const DundaNowPlayingStudioScreen(),
                '/player': (_) => const DundaMusicPlayerScreen(),
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 1. Onboarding / 3-Tap Vibe Picker Screen Preview
Widget previewVibePickerScreen() => const DundaDeviceFramePreview(
      title: '1. Vibe Picker (Onboarding)',
      child: DundaVibePickerScreen(),
    );

/// 2. Home Screen Preview
Widget previewHomeScreen() => const DundaDeviceFramePreview(
      title: '2. Home Feed',
      child: DundaHomeScreen(),
    );

/// 3. Now Playing FM Studio Screen Preview
Widget previewNowPlayingStudioScreen() => const DundaDeviceFramePreview(
      title: '3. Now Playing FM Studio',
      child: DundaNowPlayingStudioScreen(),
    );

/// 4. Music Player (Track & Lyrics & MoMo Tip) Screen Preview
Widget previewMusicPlayerScreen() => const DundaDeviceFramePreview(
      title: '4. Music Player (Aweah VIP)',
      child: DundaMusicPlayerScreen(),
    );

/// 5. Explore & Regional Charts Screen Preview
Widget previewExploreScreen() => const DundaDeviceFramePreview(
      title: '5. Explore & Charts',
      child: DundaExploreScreen(),
    );

/// 6. Library (Offline Vault) Screen Preview
Widget previewLibraryScreen() => const DundaDeviceFramePreview(
      title: '6. Library (Offline Vault)',
      child: DundaLibraryScreen(),
    );

/// 7. Profile, Micro-Pass Store & Data Guard Screen Preview
Widget previewProfileScreen() => const DundaDeviceFramePreview(
      title: '7. Profile & Micro-Passes',
      child: DundaProfileScreen(),
    );

/// 8. Artist Hub & Producer Profile (Yo Maps) Screen Preview
Widget previewArtistProfileScreen() => const DundaDeviceFramePreview(
      title: '8. Artist Hub (Yo Maps)',
      child: DundaArtistProfileScreen(),
    );

/// 9. Share Lyric Card (WhatsApp Status & SoundCode Studio) Screen Preview
Widget previewShareLyricCardScreen() => const DundaDeviceFramePreview(
      title: '9. Share Lyric Card',
      child: DundaShareLyricCardScreen(),
    );

/// 10. Settings & Legal (Dunda System Engine) Screen Preview
Widget previewSettingsScreen() => const DundaDeviceFramePreview(
      title: '10. Settings & Legal',
      child: DundaSettingsScreen(),
    );

/// 11. Privacy Policy & Data Protection (Act No. 3 of 2021) Screen Preview
Widget previewPrivacyPolicyScreen() => const DundaDeviceFramePreview(
      title: '11. Privacy & Data Protection',
      child: DundaPrivacyPolicyScreen(),
    );

/// 12. Forgot Password / Account Recovery Screen Preview
Widget previewForgotPasswordScreen() => const DundaDeviceFramePreview(
      title: '12. Forgot Password',
      child: DundaForgotPasswordScreen(),
    );

/// 13. Welcome Back / Sign In Screen Preview
Widget previewLoginScreen() => const DundaDeviceFramePreview(
      title: '13. Welcome Back (Sign In)',
      child: DundaLoginScreen(),
    );

/// 14. Create Account / Registration Screen Preview
Widget previewSignupScreen() => const DundaDeviceFramePreview(
      title: '14. Create Account (Sign Up)',
      child: DundaSignupScreen(),
    );

/// 15. Step 3 / 3 Vibe Picker ("What's Your Current Vibe?") Screen Preview
Widget previewVibeStep3Screen() => const DundaDeviceFramePreview(
      title: '15. Vibe Picker (Step 3/3)',
      child: DundaVibeStep3Screen(),
    );

/// Side-by-Side Gallery Preview of all 15 Dunda screens
/// 16. Setup Step 2 / 3 ("Listen Non-Stop in Any Minibus") Screen Preview
Widget previewCommuteStep2Screen() => const DundaDeviceFramePreview(
      title: '16. Commuter Setup (Step 2/3)',
      child: DundaCommuteStep2Screen(),
    );

/// 17. Step 01 / 03 ("The Zed Soundscape") Screen Preview
Widget previewSoundscapeStep1Screen() => const DundaDeviceFramePreview(
      title: '17. Soundscape (Step 1/3)',
      child: DundaSoundscapeStep1Screen(),
    );

/// 18. Verify Your Number (OTP & Listener Profile) Screen Preview
Widget previewVerifyOtpScreen() => const DundaDeviceFramePreview(
      title: '18. Verify OTP',
      child: DundaVerifyOtpScreen(),
    );

/// Side-by-Side Gallery Preview of all 18 Dunda screens
class DundaAllScreensGalleryPreview extends StatelessWidget {
  const DundaAllScreensGalleryPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DundaColors.surfaceContainerLowest,
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              previewVibePickerScreen(),
              const SizedBox(width: 24),
              previewHomeScreen(),
              const SizedBox(width: 24),
              previewNowPlayingStudioScreen(),
              const SizedBox(width: 24),
              previewMusicPlayerScreen(),
              const SizedBox(width: 24),
              previewExploreScreen(),
              const SizedBox(width: 24),
              previewLibraryScreen(),
              const SizedBox(width: 24),
              previewProfileScreen(),
              const SizedBox(width: 24),
              previewArtistProfileScreen(),
              const SizedBox(width: 24),
              previewShareLyricCardScreen(),
              const SizedBox(width: 24),
              previewSettingsScreen(),
              const SizedBox(width: 24),
              previewPrivacyPolicyScreen(),
              const SizedBox(width: 24),
              previewForgotPasswordScreen(),
              const SizedBox(width: 24),
              previewLoginScreen(),
              const SizedBox(width: 24),
              previewSignupScreen(),
              const SizedBox(width: 24),
              previewVibeStep3Screen(),
              const SizedBox(width: 24),
              previewCommuteStep2Screen(),
              const SizedBox(width: 24),
              previewSoundscapeStep1Screen(),
              const SizedBox(width: 24),
              previewVerifyOtpScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
