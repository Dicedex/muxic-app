import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'main.dart';
import 'screens/album_detail_screen.dart';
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
                '/home': (_) => const DundaHomeScreen(),
                '/explore': (_) => const DundaExploreScreen(),
                '/library': (_) => const DundaLibraryScreen(),
                '/library-songs': (_) => const DundaLibrarySongsScreen(),
                '/library-albums': (_) => const DundaLibraryAlbumsScreen(),
                '/album': (_) =>
                    DundaAlbumDetailScreen(album: DundaAlbumData.catalog.first),
                '/library-artists': (_) => const DundaLibraryArtistsScreen(),
                '/library-playlists': (_) =>
                    const DundaLibraryPlaylistsScreen(),
                '/library-podcasts': (_) =>
                    const DundaLibraryPodcastsScreen(),
                '/library-radio': (_) => const DundaLibraryRadioScreen(),
                '/playlist': (_) => DundaPlaylistDetailScreen(
                    playlist: DundaPlaylistData.catalog.first),
                '/profile': (_) => const DundaProfileScreen(),
                '/edit-profile': (_) => const DundaEditProfileScreen(),
                '/subscription': (_) => const DundaSubscriptionScreen(),
                '/creator-catalog': (_) =>
                    const DundaCreatorCatalogScreen(title: 'Creator Catalog'),
                '/artist': (_) => const DundaArtistProfileScreen(),
                '/settings': (_) => const DundaSettingsScreen(),
                '/privacy-policy': (_) => const DundaPrivacyPolicyScreen(),
                '/terms-of-service': (_) => const DundaTermsOfServiceScreen(),
                '/music-rights': (_) => const DundaMusicRightsScreen(),
                '/forgot-password': (_) => const DundaForgotPasswordScreen(),
                '/login': (_) => const DundaLoginScreen(),
                '/signup': (_) => const DundaSignupScreen(),
                '/verify-otp': (_) => const DundaVerifyOtpScreen(),
                '/onboarding-step1': (_) => const DundaSoundscapeStep1Screen(),
                '/onboarding-step2': (_) => const DundaCommuteStep2Screen(),
                '/onboarding-step3': (_) => const DundaVibeStep3Screen(),
                '/radio': (_) => const DundaRadioScreen(),
                '/radio-station': (_) => const DundaRadioStationScreen(),
                '/podcasts': (_) => const DundaPodcastScreen(),
                '/podcast-show': (_) => const DundaPodcastShowScreen(),
                '/podcast-player': (_) => const DundaPodcastPlayerScreen(),
                '/player': (_) => const DundaMusicPlayerScreen(),
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// 2. Home Screen Preview
@Preview(name: '2. Home Feed')
Widget previewHomeScreen() => const DundaDeviceFramePreview(
      title: '2. Home Feed',
      child: DundaHomeScreen(),
    );

/// 4. Music Player (Track & Lyrics) Screen Preview
@Preview(name: '4. Music Player (Aweah VIP)')
Widget previewMusicPlayerScreen() => const DundaDeviceFramePreview(
      title: '4. Music Player (Aweah VIP)',
      child: DundaMusicPlayerScreen(),
    );

/// 5. Explore & Regional Charts Screen Preview
@Preview(name: '5. Explore & Charts')
Widget previewExploreScreen() => const DundaDeviceFramePreview(
      title: '5. Explore & Charts',
      child: DundaExploreScreen(),
    );

/// 6. Library (Offline Vault) Screen Preview
@Preview(name: '6. Library (Offline Vault)')
Widget previewLibraryScreen() => const DundaDeviceFramePreview(
      title: '6. Library (Offline Vault)',
      child: DundaLibraryScreen(),
    );

/// 7. Profile, Micro-Pass Store & Data Guard Screen Preview
@Preview(name: '7. Profile & Micro-Passes')
Widget previewProfileScreen() => const DundaDeviceFramePreview(
      title: '7. Profile & Micro-Passes',
      child: DundaProfileScreen(),
    );

/// 8. Artist Hub & Producer Profile (Yo Maps) Screen Preview
@Preview(name: '8. Artist Hub (Yo Maps)')
Widget previewArtistProfileScreen() => const DundaDeviceFramePreview(
      title: '8. Artist Hub (Yo Maps)',
      child: DundaArtistProfileScreen(),
    );

/// 10. Settings & Legal (Dunda System Engine) Screen Preview
@Preview(name: '10. Settings & Legal')
Widget previewSettingsScreen() => const DundaDeviceFramePreview(
      title: '10. Settings & Legal',
      child: DundaSettingsScreen(),
    );

/// 11. Privacy Policy & Data Protection (Act No. 3 of 2021) Screen Preview
@Preview(name: '11. Privacy & Data Protection')
Widget previewPrivacyPolicyScreen() => const DundaDeviceFramePreview(
      title: '11. Privacy & Data Protection',
      child: DundaPrivacyPolicyScreen(),
    );

/// 12. Forgot Password / Account Recovery Screen Preview
@Preview(name: '12. Forgot Password')
Widget previewForgotPasswordScreen() => const DundaDeviceFramePreview(
      title: '12. Forgot Password',
      child: DundaForgotPasswordScreen(),
    );

/// 13. Welcome Back / Sign In Screen Preview
@Preview(name: '13. Welcome Back (Sign In)')
Widget previewLoginScreen() => const DundaDeviceFramePreview(
      title: '13. Welcome Back (Sign In)',
      child: DundaLoginScreen(),
    );

/// 14. Create Account / Registration Screen Preview
@Preview(name: '14. Create Account (Sign Up)')
Widget previewSignupScreen() => const DundaDeviceFramePreview(
      title: '14. Create Account (Sign Up)',
      child: DundaSignupScreen(),
    );

/// 15. Step 3 / 3 Vibe Picker ("What's Your Current Vibe?") Screen Preview
@Preview(name: '15. Vibe Picker (Step 3/3)')
Widget previewVibeStep3Screen() => const DundaDeviceFramePreview(
      title: '15. Vibe Picker (Step 3/3)',
      child: DundaVibeStep3Screen(),
    );

/// Side-by-Side Gallery Preview of all 15 Dunda screens
/// 16. Setup Step 2 / 3 ("Listen Non-Stop in Any Minibus") Screen Preview
@Preview(name: '16. Commuter Setup (Step 2/3)')
Widget previewCommuteStep2Screen() => const DundaDeviceFramePreview(
      title: '16. Commuter Setup (Step 2/3)',
      child: DundaCommuteStep2Screen(),
    );

/// 17. Step 01 / 03 ("The Zed Soundscape") Screen Preview
@Preview(name: '17. Soundscape (Step 1/3)')
Widget previewSoundscapeStep1Screen() => const DundaDeviceFramePreview(
      title: '17. Soundscape (Step 1/3)',
      child: DundaSoundscapeStep1Screen(),
    );

/// 18. Verify Your Number (OTP & Listener Profile) Screen Preview
@Preview(name: '18. Verify OTP')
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
              previewHomeScreen(),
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
