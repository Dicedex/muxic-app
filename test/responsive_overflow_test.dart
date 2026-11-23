import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muxic_app/screens/album_detail_screen.dart';
import 'package:muxic_app/screens/artist_portal/artist_portal_hub_screen.dart';
import 'package:muxic_app/screens/artist_profile_screen.dart';
import 'package:muxic_app/screens/commute_step2_screen.dart';
import 'package:muxic_app/screens/creator_catalog_screen.dart';
import 'package:muxic_app/screens/explore_screen.dart';
import 'package:muxic_app/screens/forgot_password_screen.dart';
import 'package:muxic_app/screens/home_screen.dart';
import 'package:muxic_app/screens/legal_screens.dart';
import 'package:muxic_app/screens/library_artists_screen.dart';
import 'package:muxic_app/screens/library_screen.dart';
import 'package:muxic_app/screens/login_screen.dart';
import 'package:muxic_app/screens/music_player_screen.dart';
import 'package:muxic_app/screens/playlist_detail_screen.dart';
import 'package:muxic_app/screens/privacy_policy_screen.dart';
import 'package:muxic_app/screens/profile_screen.dart';
import 'package:muxic_app/screens/radio_screen.dart';
import 'package:muxic_app/screens/radio_station_screen.dart';
import 'package:muxic_app/screens/settings_screen.dart';
import 'package:muxic_app/screens/signup_screen.dart';
import 'package:muxic_app/screens/soundscape_step1_screen.dart';
import 'package:muxic_app/screens/subscription_screen.dart';
import 'package:muxic_app/screens/verify_otp_screen.dart';
import 'package:muxic_app/screens/vibe_step3_screen.dart';
import 'package:muxic_app/state/dunda_state_controller.dart';
import 'package:muxic_app/widgets/dunda_motion.dart';

void main() {
  final screens = <String, Widget Function()>{
    '2. Home': () => const DundaHomeScreen(),
    '4. MusicPlayer': () => const DundaMusicPlayerScreen(),
    '5. Explore': () => const DundaExploreScreen(),
    '6. Library': () => const DundaLibraryScreen(),
    '7. Profile': () => const DundaProfileScreen(),
    '8. ArtistProfile': () => const DundaArtistProfileScreen(),
    '10. Settings': () => const DundaSettingsScreen(),
    '11. PrivacyPolicy': () => const DundaPrivacyPolicyScreen(),
    '12. ForgotPassword': () => const DundaForgotPasswordScreen(),
    '13. Login': () => const DundaLoginScreen(),
    '14. Signup': () => const DundaSignupScreen(),
    '15. VibeStep3': () => const DundaVibeStep3Screen(),
    '16. CommuteStep2': () => const DundaCommuteStep2Screen(),
    '17. SoundscapeStep1': () => const DundaSoundscapeStep1Screen(),
    '18. VerifyOtp': () => const DundaVerifyOtpScreen(),
    '19. Radio': () => const DundaRadioScreen(),
    '20. Radio Station': () => const DundaRadioStationScreen(),
    '21. Album Detail': () =>
        DundaAlbumDetailScreen(album: DundaAlbumData.catalog.first),
    '22. Playlist Detail': () =>
        DundaPlaylistDetailScreen(playlist: DundaPlaylistData.catalog.first),
    '23. Library Artists Grid': () => const DundaLibraryArtistsScreen(),
    '24. Subscription': () => const DundaSubscriptionScreen(),
    '25. TermsOfService': () => const DundaTermsOfServiceScreen(),
    '26. MusicRights': () => const DundaMusicRightsScreen(),
    '27. EditProfile': () => const DundaEditProfileScreen(),
    '28. CreatorCatalog': () => const DundaCreatorCatalogScreen(
          title: 'Creator Catalog',
          entries: [
            DundaCatalogEntry(
              title: 'Aweah',
              subtitle: 'Yo Maps • Essential Cut',
              imageUrl: '',
            ),
          ],
          creators: [
            DundaCreatorCatalogEntry(
              name: 'Mr Stash',
              role: 'Beats',
              creditsLabel: 'Verified Creator',
              imageUrl: '',
            ),
          ],
        ),
    '29. ArtistPortal': () => const DundaArtistPortalScreen(),
  };

  final viewports = <String, Size>{
    'compact_320x568': const Size(320, 568),
    'standard_360x640': const Size(360, 640),
    'tablet_800x1024': const Size(800, 1024),
  };

  for (final vp in viewports.entries) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} has no overflow on ${vp.key}',
          (WidgetTester tester) async {
        DundaStateController.instance.resetToDefaults();
        tester.view.physicalSize = vp.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: buildDundaTheme(),
            home: entry.value(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
      });
    }
  }
}
