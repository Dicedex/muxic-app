import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muxic_app/main.dart';
import 'package:muxic_app/screens/album_detail_screen.dart';
import 'package:muxic_app/screens/artist_profile_screen.dart';
import 'package:muxic_app/screens/commute_step2_screen.dart';
import 'package:muxic_app/screens/creator_catalog_screen.dart';
import 'package:muxic_app/screens/explore_screen.dart';
import 'package:muxic_app/screens/forgot_password_screen.dart';
import 'package:muxic_app/screens/home_screen.dart';
import 'package:muxic_app/screens/legal_screens.dart';
import 'package:muxic_app/screens/library_albums_screen.dart';
import 'package:muxic_app/screens/library_artists_screen.dart';
import 'package:muxic_app/screens/library_playlists_screen.dart';
import 'package:muxic_app/screens/library_screen.dart';
import 'package:muxic_app/screens/library_songs_screen.dart';
import 'package:muxic_app/screens/login_screen.dart';
import 'package:muxic_app/screens/music_player_screen.dart';
import 'package:muxic_app/screens/playlist_detail_screen.dart';
import 'package:muxic_app/screens/podcast_player_screen.dart';
import 'package:muxic_app/screens/podcast_screen.dart';
import 'package:muxic_app/screens/podcast_show_screen.dart';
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
import 'package:muxic_app/services/radio_api_service.dart';
import 'package:muxic_app/state/dunda_state_controller.dart';
import 'package:muxic_app/widgets/dunda_mini_player.dart';
import 'package:muxic_app/widgets/dunda_motion.dart';
import 'package:muxic_app/widgets/library_toggle_button.dart';
import 'package:muxic_app/widgets/swipeable_song_row.dart';

void main() {
  setUp(() {
    DundaStateController.instance.resetToDefaults();
  });

  testWidgets('DundaApp launches directly into DundaHomeScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DundaApp());
    expect(find.text('LIVE FM'), findsOneWidget);
    expect(find.text('Podcasts'), findsOneWidget);
  });

  testWidgets('Dunda Home Screen renders all sections and toggles LITE/HQ',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaHomeScreen(),
      ),
    );

    expect(find.text('Good Evening, Chileshe'), findsNothing);
    expect(find.text('LIVE NOW'), findsNothing);
    expect(find.text('LIVE FM'), findsOneWidget);
    expect(find.text('Try Again (Deluxe)'), findsWidgets);
    // Live FM radio card is positioned below the sliding hero banner
    final heroY = tester.getTopLeft(find.text('TOP RELEASES')).dy;
    final liveFmY = tester.getTopLeft(find.text('LIVE FM')).dy;
    expect(liveFmY > heroY, isTrue);
    // Both hero banner buttons share identical height and width
    final bannerBtns = find.byType(DundaBannerButton);
    expect(bannerBtns, findsNWidgets(2));
    expect(tester.getSize(bannerBtns.at(0)), tester.getSize(bannerBtns.at(1)));
    expect(tester.getSize(bannerBtns.at(0)).height, 44.0);
    expect(find.text('Jump Back In'), findsOneWidget);
    expect(find.text('Must Listen'), findsOneWidget);
    expect(find.text('New Arrivals'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Broke Nolunger'), findsOneWidget);
    expect(find.text('Genres & Sounds'), findsOneWidget);
    expect(find.text('Podcasts'), findsOneWidget);
    expect(find.text('Tech Pulse'), findsOneWidget);
    expect(find.text('Afrobeats'), findsOneWidget);
    expect(find.text('Amapiano'), findsOneWidget);
    expect(find.text('Producers & Beatmakers'), findsOneWidget);
    expect(find.text('Ready Offline'), findsNothing);
    expect(find.byIcon(Icons.person_outline_rounded), findsNothing);
    expect(find.text('Yo Maps - Aweah'), findsOneWidget);
  });

  testWidgets('Dunda Music Player Screen renders track & lyrics cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );

    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);
    expect(find.text('Yo Maps'), findsOneWidget);
    expect(find.text('Prod. by Mr Stash (Kalandanya Music)'), findsOneWidget);
    expect(find.text('Live Lyrics'), findsOneWidget);

    expect(find.text('Downloaded'), findsNothing);
    expect(find.text('DATA SAVER'), findsNothing);
    expect(find.text('HI-FI AUDIO'), findsNothing);
    expect(find.byIcon(Icons.speaker_group_outlined), findsNothing);
    expect(find.text('Now Playing Studio'), findsNothing);
    expect(find.text('Speaker'), findsNothing);
    expect(find.text('Best'), findsNothing);
    expect(find.text('Boost Artist'), findsNothing);
    expect(find.text('Share Lyric'), findsNothing);
    expect(find.text('Save Track'), findsNothing);
    expect(find.text('Tip Yo Maps Directly'), findsNothing);
  });

  testWidgets(
      'Dunda Explore Screen renders search, charts, beatmakers & genres',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaExploreScreen(),
      ),
    );

    expect(find.text('Top Charts'), findsOneWidget);
    expect(find.text('Top 20 Global'), findsOneWidget);
    expect(find.text('Show More'), findsOneWidget);
    expect(find.text('Never Fold'), findsNothing);

    await tester.tap(find.text('Show More'));
    await tester.pump();
    expect(find.text('Show Less'), findsOneWidget);
    expect(find.text('Never Fold'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Find by Beatmaker'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Explore Genres & Vibes'), findsOneWidget);
    expect(find.text("What's playing near you?"), findsNothing);
  });

  testWidgets(
      'Dunda Library (Offline Vault) Screen renders and toggles Zero-Data',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibraryScreen(),
      ),
    );

    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('Songs'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('Liked Songs'), findsNothing);
    expect(find.text('Downloaded Only'), findsNothing);
    expect(find.text('Auto-Save on Wi-Fi'), findsNothing);
    expect(find.text('Recently Added'), findsNothing);

    // Verify category order: Songs -> Albums -> Artists -> Playlists
    final songsY = tester.getTopLeft(find.text('Songs')).dy;
    final albumsY = tester.getTopLeft(find.text('Albums')).dy;
    final artistsY = tester.getTopLeft(find.text('Artists')).dy;
    final playlistsY = tester.getTopLeft(find.text('Playlists')).dy;
    expect(songsY < albumsY, isTrue);
    expect(albumsY < artistsY, isTrue);
    expect(artistsY < playlistsY, isTrue);
  });

  testWidgets(
      'Dunda Profile & Settings Screen renders user info, organized settings, and subscription card below',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaProfileScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Chileshe Mwewa'), findsOneWidget);
    expect(find.text('@chileshe_beats'), findsOneWidget);
    expect(find.text('chileshe.mwewa@dunda.fm'), findsOneWidget);
    expect(find.text('+260 97 412 8890'), findsOneWidget);
    expect(find.text('Lusaka, Zambia • Member since 2024'), findsOneWidget);
    expect(find.text('Active VIP Listener'), findsNothing);
    expect(find.text('VIP'), findsNothing);
    expect(find.text('Explore Passes & Add-ons'), findsNothing);
    expect(find.text('Preferences & Account'), findsOneWidget);
    expect(find.text('Audio Quality & Playback'), findsOneWidget);
    expect(find.text('Data Saver Mode'), findsOneWidget);
    expect(find.text('Storage & SD Stash'), findsOneWidget);
    expect(find.text('Alerts & Language'), findsOneWidget);
    expect(find.text('Subscription'), findsOneWidget);
    expect(find.text('7-Day Unlimited Commuter'), findsOneWidget);
    expect(find.text('Rules & Legal Info'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);

    // Subscription card is positioned below Preferences & Account
    final prefsY = tester.getTopLeft(find.text('Preferences & Account')).dy;
    final subY = tester.getTopLeft(find.text('Subscription')).dy;
    expect(subY > prefsY, isTrue);

    // Tapping Subscription card opens DundaSubscriptionScreen
    await Scrollable.ensureVisible(
      tester.element(find.text('7-Day Unlimited Commuter')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('7-Day Unlimited Commuter'));
    await tester.pumpAndSettle();

    expect(find.text('Available Plans & Options'), findsOneWidget);
    expect(find.text('30-Day Dunda Plus'), findsOneWidget);
    expect(find.text('Payment & Billing'), findsOneWidget);
  });

  testWidgets(
      'Dunda Artist Profile Screen renders Yo Maps hub and toggles Follow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaArtistProfileScreen(),
      ),
    );

    expect(find.text('Yo Maps'), findsOneWidget);
    expect(find.text('VERIFIED ARTIST & MASTER PRODUCER'), findsOneWidget);
    expect(find.text('Follow (1.2M)'), findsOneWidget);
    expect(find.text('Komando (Deluxe Live)'), findsOneWidget);
    expect(find.text('Popular Tracks'), findsOneWidget);
    expect(find.text('Beats He Produced'), findsOneWidget);
    expect(find.text('Upcoming Tour & Live'), findsOneWidget);
    expect(find.text('About Yo Maps'), findsOneWidget);

    await tester.tap(find.text('Follow (1.2M)'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Following (1.2M)'), findsOneWidget);
  });

  testWidgets('Dunda Settings Screen delegates to unified Profile & Settings',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaSettingsScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy & Data Protection'), findsOneWidget);
    expect(find.text('Music Rights & Artist Pay'), findsOneWidget);
    expect(find.text('Rules & Legal Info'), findsOneWidget);
    expect(find.text('Dunda Music & Radio • v2.4.1'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
  });

  testWidgets(
      'Dunda Privacy Policy Screen renders TL;DR, 6 accordions, DPO & statutory controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPrivacyPolicyScreen(),
      ),
    );

    expect(find.text('GLOBAL DATA PROTECTION'), findsOneWidget);
    expect(find.text('Privacy Policy & Data Protection'), findsOneWidget);
    expect(find.text('QUICK SUMMARY'), findsOneWidget);
    expect(find.text('We Never Sell Your Info'), findsOneWidget);
    expect(find.text('We Never Save Your PIN'), findsOneWidget);
    expect(find.text('Stored in Southern Africa'), findsOneWidget);
    // Verify headings & sub-headings use dark high-contrast ink colors
    expect(
      tester.widget<Text>(find.text('Privacy Policy & Data Protection')).style?.color,
      DundaColors.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('QUICK SUMMARY')).style?.color,
      DundaColors.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('We Never Sell Your Info')).style?.color,
      DundaColors.onSurface,
    );
    expect(
      tester.widget<Text>(find.text('6 Topics')).style?.color,
      DundaColors.onSurfaceVariant,
    );
    expect(find.text('Privacy Details & Rules'), findsOneWidget);
    expect(find.text('6 Topics'), findsOneWidget);
    expect(find.text('Global Privacy Rules'), findsOneWidget);
    expect(find.text('What Info We Collect'), findsOneWidget);
    expect(find.text('Saved Songs & SD Card Privacy'), findsOneWidget);
    expect(find.text('Mobile Money & Data-Free Rules'), findsOneWidget);
    expect(find.text('Live Radio & Shoutout Messages'), findsOneWidget);
    expect(find.text('Your Rights'), findsOneWidget);
    expect(find.text('Privacy Help Desk'), findsOneWidget);
    expect(find.text('dpo@dunda.co.zm'), findsOneWidget);
    expect(find.text('Download My Info'), findsWidgets);
    expect(find.text('Delete My Account & Saved Songs'), findsOneWidget);

    // Toggle Section 2 open and verify its content appears
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -450),
    );
    await tester.pump();
    await tester.tap(find.text('What Info We Collect'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.textContaining('Our Promise: Dunda NEVER asks for, sees, or saves'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Terms of Service and Music Rights legal screens render with dark headings',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaTermsOfServiceScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Terms of Service & Usage Rules'), findsOneWidget);
    expect(find.text('Eligibility & Account Security'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.text('Terms of Service & Usage Rules'))
          .style
          ?.color,
      DundaColors.onSurface,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicRightsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Music Rights & Artist Pay'), findsOneWidget);
    expect(find.text('Music Rights & Artist Payouts'), findsOneWidget);
    expect(find.text('Streaming Royalties & Split Accounting'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.text('Music Rights & Artist Payouts'))
          .style
          ?.color,
      DundaColors.onSurface,
    );
  });

  testWidgets(
      'Shared DundaStateController syncs tracks, quality, likes & artist follows across screens',
      (WidgetTester tester) async {
    final state = DundaStateController.instance;

    // 1. Skip to next track ('Fwedede') and verify Home Mini-Player reflects it
    state.nextTrack();
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaHomeScreen(),
      ),
    );
    expect(find.text('Dizmo ft. Jae Cash - Fwedede'), findsOneWidget);

    // 2. Follow Yo Maps via state controller and verify Artist Profile shows Following
    state.toggleFollowArtist('Yo Maps');
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaArtistProfileScreen(),
      ),
    );
    expect(find.text('Following (1.2M)'), findsOneWidget);
  });

  testWidgets(
      'Dunda Forgot Password Screen switches SMS/Email tabs and dispatches code',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaForgotPasswordScreen(),
      ),
    );

    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Via SMS / WhatsApp (Instant)'), findsOneWidget);
    expect(find.text('Via Email'), findsOneWidget);
    expect(find.text('ZM'), findsOneWidget);
    expect(find.text('+260'), findsOneWidget);
    expect(find.text('Send Reset Code'), findsOneWidget);

    // Switch to Via Email mode -> hides ZM +260 pill
    await tester.tap(find.text('Via Email'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('ZM'), findsNothing);

    // Switch back to Via SMS mode -> shows ZM +260 pill
    await tester.tap(find.text('Via SMS / WhatsApp (Instant)'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('ZM'), findsOneWidget);

    // Tap Send Reset Code -> shows Sending Code... then after 900ms shows Code Sent + toast
    await tester.ensureVisible(find.text('Send Reset Code'));
    await tester.tap(find.text('Send Reset Code'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sending Code...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Code Sent'), findsOneWidget);
    expect(find.text('Code Sent!'), findsOneWidget);
  });

  testWidgets(
      'Dunda Login Screen renders Welcome Back form and toggles password visibility',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLoginScreen(),
      ),
    );

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Mobile Number or Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(
      find.text('Your number and password are always safe'),
      findsOneWidget,
    );

    // Toggle password visibility icon
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets(
      'Dunda Signup Screen renders Create Account form and auto-detects carriers',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaSignupScreen(),
      ),
    );

    expect(find.text('GLOBAL STREAM & LIVE FM'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Create Password'), findsOneWidget);
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.text('Create Free Account'), findsOneWidget);

    // Enter '97' into Mobile Number field -> auto-detects 'Airtel'
    final mobileField = find.widgetWithText(TextField, '97X XXX XXX');
    await tester.enterText(mobileField, '978429910');
    await tester.pump();
    expect(find.text('Airtel'), findsOneWidget);

    // Enter '96' into Mobile Number field -> auto-detects 'MTN MoMo'
    await tester.enterText(mobileField, '960003863');
    await tester.pump();
    expect(find.text('MTN MoMo'), findsOneWidget);

    // Enter '95' into Mobile Number field -> auto-detects 'Zamtel Kwacha'
    await tester.enterText(mobileField, '955112233');
    await tester.pump();
    expect(find.text('Zamtel Kwacha'), findsOneWidget);
  });

  testWidgets(
      'Dunda Vibe Step 3 Screen renders genres, artists, stations & updates counter',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaVibeStep3Screen(),
      ),
    );

    expect(find.text('STEP 3 / 3'), findsOneWidget);
    expect(find.text('FINAL STEP'), findsOneWidget);
    expect(find.text("What's Your Current Vibe?"), findsOneWidget);
    expect(find.text('Top Global & African Genres'), findsOneWidget);
    expect(find.text('Featured Local Artists'), findsOneWidget);
    expect(find.text('Preferred Live FM Broadcast'), findsOneWidget);
    expect(find.text('5 Selected • Feed Ready!'), findsOneWidget);
    expect(find.text('Open My Music Feed'), findsOneWidget);

    // Tap 'Afrobeats Global' to select a 6th item
    await tester.tap(find.text('Afrobeats Global'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('6 Selected • Feed Ready!'), findsOneWidget);
  });

  testWidgets(
      'Dunda Commute Step 2 Screen renders minibus settings, toggles profile & saves',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const DundaCommuteStep2Screen(),
        routes: {
          '/onboarding-step3': (_) => const DundaVibeStep3Screen(),
        },
      ),
    );

    expect(find.text('SETUP STEP 2/3'), findsOneWidget);
    expect(find.text('Listen Non-Stop in Any Minibus 🚐'), findsOneWidget);
    expect(find.text('Data Saver'), findsOneWidget);
    expect(find.text('Best Sound (HD)'), findsOneWidget);
    expect(find.text('Vehicle Bass & Clarity Boost'), findsOneWidget);
    expect(find.text('Save directly to Micro-SD'), findsOneWidget);
    expect(find.text('Save & Continue'), findsOneWidget);

    // Scroll down to Save & Continue and tap -> 'Saving profile...' -> 600ms -> 'Saved! Loading Step 3...'
    await tester.ensureVisible(find.text('Save & Continue'));
    await tester.tap(find.text('Save & Continue'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Saving profile...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 550));
    expect(find.text('Saved! Loading Step 3...'), findsOneWidget);

    // Wait for auto-advance to Step 3
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('STEP 3 / 3'), findsOneWidget);
  });

  testWidgets('Dunda Soundscape Step 1 Screen renders hero, value deck & CTA',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaSoundscapeStep1Screen(),
      ),
    );

    expect(find.text('GLOBAL AUDIO'), findsOneWidget);
    expect(find.text('READY TO PLAY'), findsOneWidget);
    expect(find.text('STEP 01 / 03'), findsOneWidget);
    expect(find.text("The Beat, Anywhere You Move"), findsOneWidget);
    expect(find.text('Live FM Studios'), findsOneWidget);
    expect(find.text('Zero Data Bundles'), findsOneWidget);
    expect(find.text('Smart Minibus Mode'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets(
      'Dunda Verify OTP Screen renders 4-digit PIN, autofill & dialect chips',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaVerifyOtpScreen(),
      ),
    );

    expect(find.text('Verify your number'), findsOneWidget);
    expect(find.text('AIRTEL ZM'), findsOneWidget);
    expect(find.text('+260 97 458 9211'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(find.text('TAP TO FILL'), findsOneWidget);
    expect(find.text('Listener Profile Setup'), findsOneWidget);
    expect(find.text('Verify & Start Listening'), findsOneWidget);

    // Tap TAP TO FILL -> fills Box 4 with '4'
    await tester.tap(find.text('TAP TO FILL'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('Dunda Radio Screen renders stations, categories & placeholders',
      (WidgetTester tester) async {
    RadioApiService.saveCachedStations(const [
      RadioStationModel(
        id: '1',
        name: 'NPR News',
        frequency: 'News',
        subtitle: 'News • English',
        imageUrl: '',
        streamUrl: 'https://npr-ice.streamguys1.com/live.mp3',
        category: 'News',
      ),
      RadioStationModel(
        id: '2',
        name: 'KEXP',
        frequency: 'Indie',
        subtitle: 'Indie • English',
        imageUrl: '',
        streamUrl: 'https://kexp-mp3-128.streamguys1.com/kexp128.mp3',
        category: 'Indie',
      ),
    ]);
    addTearDown(RadioApiService.clearCache);

    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Radio'), findsOneWidget);
    expect(find.text('FEATURED STATION'), findsOneWidget);
    expect(find.text('NPR News'), findsAtLeastNWidgets(2));
    expect(find.text('LISTEN NOW'), findsOneWidget);
    expect(find.text('TOP STATIONS'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pump();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('News'), findsAtLeastNWidgets(1));
    expect(find.text('Indie'), findsAtLeastNWidgets(1));

    await tester.tap(find.byIcon(Icons.newspaper_rounded));
    await tester.pump();
    expect(find.text('NEWS (1)'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pump();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pump();
    expect(find.text('See All (1)'), findsAtLeastNWidgets(1));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 800));
    await tester.pump();
    await tester.tap(find.text('MY LIST'));
    await tester.pump();
    expect(find.text('SAVED'), findsOneWidget);
  });

  testWidgets(
      'Dunda Radio Station Screen renders player, station queue & about without locations',
      (WidgetTester tester) async {
    RadioApiService.saveCachedStations([
      const RadioStationModel(
        id: 'npr_1',
        name: 'NPR News',
        frequency: 'News',
        subtitle: 'News • English',
        imageUrl: '',
        streamUrl: 'https://npr-ice.streamguys1.com/live.mp3',
        category: 'News',
      ),
      const RadioStationModel(
        id: 'kexp_1',
        name: 'KEXP',
        frequency: 'Indie',
        subtitle: 'Indie • English',
        imageUrl: '',
        streamUrl: 'https://kexp-mp3-128.streamguys1.com/kexp128.mp3',
        category: 'Indie',
      ),
    ]);
    addTearDown(() async {
      await RadioAudioController.instance.stop();
      RadioApiService.clearCache();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioStationScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('NPR NEWS'), findsNWidgets(2));
    expect(find.text('NOW ON AIR'), findsOneWidget);
    expect(find.text('Station Queue'), findsOneWidget);
    expect(find.text('KEXP'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('News'), findsAtLeastNWidgets(1));
    expect(find.text('Live Stream Active'), findsOneWidget);
    expect(find.textContaining('Lusaka'), findsNothing);
    expect(find.textContaining('Zambia'), findsNothing);
    expect(find.textContaining('DJ Fresh'), findsNothing);
  });

  test('RadioApiService parses /radio payloads, filters disabled & proxies HLS',
      () async {
    const wrappedPayload = '''
    {
      "RADIO_STATIONS": [
        {
          "id": "1",
          "name": "Power FM",
          "frequency": "99.7 MHz",
          "streamUrl": "https://stream.example.com/live.m3u8",
          "disabled": false
        },
        {
          "id": "2",
          "name": "Offline Station",
          "frequency": "90.1 MHz",
          "disabled": true
        }
      ]
    }
    ''';

    final stations = RadioApiService.parseStations(wrappedPayload);
    expect(stations.length, 1);
    expect(stations.first.name, 'Power FM');
    expect(stations.first.frequency, '99.7 MHz');

    const api = RadioApiService();
    expect(
      api.resolveStreamUrl(stations.first.streamUrl),
      'https://onani-api-v2.kakindamwaanga.workers.dev/proxy?url=https%3A%2F%2Fstream.example.com%2Flive.m3u8',
    );
    expect(
      api.resolveStreamUrl('https://stream.example.com/audio.mp3'),
      'https://stream.example.com/audio.mp3',
    );
    expect(
      RadioAudioController.instance
          .buildCandidateStreamUrls('http://stream.example.com/live.mp3'),
      [
        'http://stream.example.com/live.mp3',
        'https://stream.example.com/live.mp3',
        'https://onani-api-v2.kakindamwaanga.workers.dev/proxy?url=http%3A%2F%2Fstream.example.com%2Flive.mp3',
      ],
    );

    // SWR cache & favorites controller verification
    RadioApiService.clearCache();
    RadioApiService.saveCachedStations(stations);
    expect(RadioApiService.isCacheFresh, isTrue);
    final firstYield = await api
        .watchStations(timeout: const Duration(milliseconds: 50))
        .first;
    expect(firstYield.length, 1);
    expect(firstYield.first.name, 'Power FM');

    final favs = RadioFavoritesController.instance;
    favs.clear();
    expect(favs.isFavorite('1'), isFalse);
    favs.toggle(stations.first);
    expect(favs.isFavorite('1'), isTrue);
    favs.toggle(stations.first);
    expect(favs.isFavorite('1'), isFalse);

    // RadioAudioController playlist cycling, toggle & stop verification
    final audio = RadioAudioController.instance;
    await audio.stop();
    const secondStation = RadioStationModel(
      id: '2',
      name: 'Hot FM',
      frequency: '91.3 MHz',
      subtitle: 'Live Hits',
      imageUrl: '',
      streamUrl: 'https://stream.example.com/hot.mp3',
    );
    final playlist = [stations.first, secondStation];
    await audio.play(stations.first, playlist);
    expect(audio.state.currentStation?.id, '1');
    expect(audio.state.isPlaying, isTrue);

    audio.togglePlayPause();
    expect(audio.state.isPlaying, isFalse);

    await audio.playNext();
    expect(audio.state.currentStation?.id, '2');
    expect(audio.state.isPlaying, isTrue);

    await audio.playPrevious();
    expect(audio.state.currentStation?.id, '1');

    audio.setVolume(1.5);
    expect(audio.volume, 1.0);
    await audio.stop();
    expect(audio.state.currentStation, isNull);
  });

  testWidgets(
      'Dunda Podcast Screen renders categories, hero spotlight, shows & episodes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPodcastScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Podcasts'), findsOneWidget);
    expect(find.text('DUNDA PODCASTS'), findsOneWidget);
    expect(find.text('Music & Culture'), findsOneWidget);
    expect(find.text('Play Episode'), findsOneWidget);
    expect(find.text('Transit Cache'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
    await tester.pump();
    await tester.tap(find.text('Play Episode'));
    await tester.pump();
    expect(find.text('Pause Episode'), findsOneWidget);

    // Search icon pops up the search sheet bar cleanly
    await tester.tap(find.byKey(const Key('podcast_search_icon')));
    await tester.pumpAndSettle();
    expect(find.text('Search podcasts, hosts, topics…'), findsOneWidget);
  });

  testWidgets(
      'Dunda Podcast Show Detail Screen renders hero, subscribe, episodes & hosts',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPodcastShowScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('That Zed Podcast'), findsNWidgets(2));
    expect(find.text('Subscribed'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pump();
    await tester.tap(find.text('Subscribed'));
    await tester.pump();
    expect(find.text('Subscribe'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump();
    expect(find.text('About the Show'), findsOneWidget);
    expect(find.text('All Episodes'), findsOneWidget);
  });

  testWidgets(
      'Dunda Podcast Player Screen renders controls, chapters & live transcript',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPodcastPlayerScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('NOW PLAYING'), findsOneWidget);
    expect(find.text('That Zed Podcast'), findsOneWidget);
    expect(find.text('1.2x'), findsOneWidget);
    expect(find.text('45m'), findsOneWidget);

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -350));
    await tester.pump();
    await tester.tap(find.text('1.2x'));
    await tester.pump();
    expect(find.text('1.5x'), findsOneWidget);

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pump();
    expect(find.text('Episode Chapters'), findsOneWidget);
    expect(find.text('Live Transcript'), findsOneWidget);
  });

  testWidgets('Library sub-screens render Songs, Albums, Artists & Playlists',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DundaLibrarySongsScreen()),
    );
    expect(find.text('All Songs'), findsOneWidget);
    expect(find.text('Shuffle All (142)'), findsOneWidget);
    expect(find.text('Zed Beats'), findsOneWidget);
    expect(find.text('Aweah'), findsWidgets);
    expect(find.text('Ku Wire'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: DundaLibraryAlbumsScreen()),
    );
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Try Again (Deluxe)'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: DundaLibraryArtistsScreen()),
    );
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Yo Maps'), findsWidgets);
    expect(find.text('Chef 187'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: DundaLibraryPlaylistsScreen()),
    );
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('New Playlist'), findsOneWidget);
    expect(find.text('Global Hits 2025 Offline'), findsOneWidget);
  });

  testWidgets(
      'Tapping an album opens DundaAlbumDetailScreen with cover, songs & footnote',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DundaLibraryAlbumsScreen()),
    );

    await tester.tap(find.text('Try Again (Deluxe)'));
    await tester.pumpAndSettle();

    expect(find.text('ALBUM • 2025'), findsOneWidget);
    expect(find.text('Play Album'), findsOneWidget);
    expect(find.text('Shuffle'), findsOneWidget);
    expect(find.text('Aweah (Acoustic VIP)'), findsWidgets);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('ALBUM INFORMATION'), findsOneWidget);
    expect(find.text('March 14, 2025'), findsOneWidget);
    expect(find.text('Olios Records / Kalandanya Music'), findsOneWidget);

    // Header library toggle: starts in library (check) -> tap removes (+) -> tap re-adds (check)
    final headerToggle = find.byType(LibraryToggleButton);
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    await tester.tap(headerToggle);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.add_rounded)),
      findsOneWidget,
    );
    await tester.tap(headerToggle);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );

    // Songs not yet in library show a '+' icon that disappears once added
    final addSongIconsFinder = find.descendant(
      of: find.byType(AddToLibraryIcon),
      matching: find.byIcon(Icons.add_rounded),
    );
    final addSongIconsBefore = tester.widgetList(addSongIconsFinder).length;
    expect(addSongIconsBefore, greaterThan(0));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    await tester.tap(addSongIconsFinder.first);
    await tester.pumpAndSettle();
    final addSongIconsAfter = tester.widgetList(addSongIconsFinder).length;
    expect(addSongIconsAfter, addSongIconsBefore - 1);
  });

  testWidgets(
      'Tapping a playlist opens DundaPlaylistDetailScreen with creator, songs & footnote',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DundaLibraryPlaylistsScreen()),
    );

    // Playlist not yet in library (Drive Time Mix) shows '+' which disappears once added
    final playlistAddIconsBefore = tester
        .widgetList(find.descendant(
          of: find.byType(AddToLibraryIcon),
          matching: find.byIcon(Icons.add_rounded),
        ))
        .length;
    expect(playlistAddIconsBefore, 1);
    await tester.tap(
      find
          .descendant(
            of: find.byType(AddToLibraryIcon),
            matching: find.byIcon(Icons.add_rounded),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AddToLibraryIcon),
        matching: find.byIcon(Icons.add_rounded),
      ),
      findsNothing,
    );

    expect(find.text('By Dunda Editorial • 6 tracks'), findsOneWidget);
    await tester.tap(find.text('Global Hits 2025 Offline'));
    await tester.pumpAndSettle();

    expect(find.text('Created by Dunda Editorial'), findsOneWidget);
    expect(find.text('Play Playlist'), findsOneWidget);
    expect(find.text('Shuffle'), findsOneWidget);
    expect(find.text('Aweah (Acoustic VIP)'), findsWidgets);
    expect(find.text('So Che'), findsOneWidget);
    expect(find.text('PLAYLIST INFORMATION'), findsOneWidget);
    expect(find.text('Dunda Editorial (@dunda_curators)'), findsOneWidget);
    expect(find.text('Official Editorial Playlist'), findsOneWidget);

    // Header library toggle on Playlist Detail
    final headerToggle = find.byType(LibraryToggleButton);
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    await tester.tap(headerToggle);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.add_rounded)),
      findsOneWidget,
    );
    await tester.tap(headerToggle);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: headerToggle, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
  });

  testWidgets('Now Playing artwork swipes left and right between songs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );

    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);

    // Swipe left on artwork PageView -> next track (Fwedede)
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Fwedede'), findsOneWidget);

    // Swipe right on artwork PageView -> back to previous track
    await tester.drag(find.byType(PageView), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);
  });

  testWidgets('Mini-Player swipes left and right to skip songs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: DundaMiniPlayer()),
        ),
      ),
    );

    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);

    // Fling left -> next track
    await tester.fling(
        find.byType(DundaMiniPlayer), const Offset(-200, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('Fwedede'), findsOneWidget);

    // Fling right -> previous track
    await tester.fling(find.byType(DundaMiniPlayer), const Offset(200, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);
  });

  testWidgets(
      'Song rows support swipe-right to queue and swipe-left for library',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibrarySongsScreen(),
      ),
    );

    final firstRow = find.byType(SwipeableSongRow).first;
    expect(DundaStateController.instance.queuedSongTitles, isEmpty);
    expect(DundaStateController.instance.isSongInLibrary('Aweah'), isTrue);

    // Swipe right -> Add to Queue
    await tester.drag(firstRow, const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(DundaStateController.instance.queuedSongTitles, contains('Aweah'));

    // Swipe left -> Remove from Library Songs
    await tester.drag(firstRow, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(DundaStateController.instance.isSongInLibrary('Aweah'), isFalse);

    // Swipe left again -> Re-add to Library Songs
    await tester.drag(firstRow, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(DundaStateController.instance.isSongInLibrary('Aweah'), isTrue);
  });

  testWidgets('Lyrics card has subtle full-screen option that opens and closes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );

    final expandIcon = find.byIcon(Icons.open_in_full_rounded);
    await tester.ensureVisible(expandIcon);
    await tester.pumpAndSettle();
    expect(expandIcon, findsOneWidget);

    await tester.tap(expandIcon);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close_fullscreen_rounded), findsOneWidget);
    expect(
      find.text('Aweah, aweah — listen to the melody rise...'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.close_fullscreen_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_fullscreen_rounded), findsNothing);
  });

  testWidgets('Pressing a song opens its album or single release screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibrarySongsScreen(),
      ),
    );

    // Pressing "Aweah" opens its Album release screen (Try Again Deluxe)
    await tester.tap(find.text('Aweah').first);
    await tester.pumpAndSettle();
    expect(find.text('Try Again (Deluxe)'), findsWidgets);
    expect(find.text('Play Album'), findsOneWidget);

    // Go back and press a standalone single ("So Che")
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('So Che'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('So Che'));
    await tester.pumpAndSettle();
    expect(find.text('SINGLE • 2025'), findsOneWidget);
    expect(find.text('Play Single'), findsOneWidget);
  });

  testWidgets('Play icon button plays the entire album without opening detail',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibraryAlbumsScreen(),
      ),
    );

    final playAlbumBtn = find.byTooltip('Play entire album').first;
    await tester.tap(playAlbumBtn);
    await tester.pumpAndSettle();

    expect(
      DundaStateController.instance.activeReleaseTitle,
      'Try Again (Deluxe)',
    );
    expect(DundaStateController.instance.isPlaying, isTrue);
    expect(
      DundaStateController.instance.queuedSongTitles.length,
      greaterThan(1),
    );
  });

  testWidgets(
      'Sliding Mini-Player up expands Now Playing and sliding Now Playing down collapses it',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibrarySongsScreen(),
      ),
    );

    expect(find.byType(DundaMiniPlayer), findsOneWidget);
    expect(find.byType(DundaMusicPlayerScreen), findsNothing);

    // Slide Mini-Player upward -> expands full-screen Now Playing
    await tester.fling(
      find.byType(DundaMiniPlayer),
      const Offset(0, -160),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.byType(DundaMusicPlayerScreen), findsOneWidget);

    // Slide Now Playing downward -> collapses back to Mini-Player
    await tester.drag(
      find.byKey(const Key('now_playing_drag_handle')),
      const Offset(0, 260),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DundaMusicPlayerScreen), findsNothing);
    expect(find.byType(DundaMiniPlayer), findsOneWidget);
  });

  testWidgets(
      'Radio and Podcast players support slide-down collapse and full-screen transcript',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(DundaPodcastPlayerScreen.buildRoute()),
                  child: const Text('Open Podcast'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(DundaRadioStationScreen.buildRoute()),
                  child: const Text('Open Radio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Open Podcast Player, open full-screen transcript, close it, then slide down to collapse
    await tester.tap(find.text('Open Podcast'));
    await tester.pumpAndSettle();
    expect(find.byType(DundaPodcastPlayerScreen), findsOneWidget);

    final expandTranscript = find.byIcon(Icons.open_in_full_rounded);
    await Scrollable.ensureVisible(
      tester.element(expandTranscript),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(expandTranscript);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_fullscreen_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_fullscreen_rounded));
    await tester.pumpAndSettle();

    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('podcast_player_drag_handle'))),
      alignment: 0.0,
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const Key('podcast_player_drag_handle')),
      const Offset(0, 260),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DundaPodcastPlayerScreen), findsNothing);

    // Open Radio Player, then slide down to collapse
    await tester.tap(find.text('Open Radio'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(DundaRadioStationScreen), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('radio_player_drag_handle')),
      const Offset(0, 260),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.byType(DundaRadioStationScreen), findsNothing);
  });

  testWidgets(
      'App mini player can be completely cancelled via X button and restored on play',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: DundaMiniPlayer()),
        ),
      ),
    );

    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);
    expect(DundaStateController.instance.isMiniPlayerVisible, isTrue);

    // Tap X button on the collapsed mini player -> completely hides & stops
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(DundaStateController.instance.isMiniPlayerVisible, isFalse);
    expect(DundaStateController.instance.isPlaying, isFalse);
    expect(find.text('Aweah (Acoustic VIP)'), findsNothing);

    // Selecting a track restores the mini player
    DundaStateController.instance.selectTrackById('fwedede');
    await tester.pumpAndSettle();
    expect(DundaStateController.instance.isMiniPlayerVisible, isTrue);
    expect(find.text('Fwedede'), findsOneWidget);
  });

  testWidgets(
      'Podcast and Radio mini players support horizontal swipe and close cancellation',
      (WidgetTester tester) async {
    // 1. Podcast Screen mini player swipe & close
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPodcastScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final podcastMini = find.byKey(const Key('podcast_mini_player'));
    expect(podcastMini, findsOneWidget);
    expect(
      find.descendant(
        of: podcastMini,
        matching: find.text(
            'Yo Maps on Scaling Beats to Global Arenas & Studio Evolution'),
      ),
      findsOneWidget,
    );

    // Swipe left -> next episode
    await tester.fling(
      podcastMini,
      const Offset(-250, 0),
      900,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(
        of: podcastMini,
        matching: find.text('Market Chronicles & Weekend Commute Stories'),
      ),
      findsOneWidget,
    );

    // Swipe right -> previous episode
    await tester.fling(
      podcastMini,
      const Offset(250, 0),
      900,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(
        of: podcastMini,
        matching: find.text(
            'Yo Maps on Scaling Beats to Global Arenas & Studio Evolution'),
      ),
      findsOneWidget,
    );

    // Close X cancels podcast mini player completely
    await tester.tap(find.descendant(
      of: podcastMini,
      matching: find.byIcon(Icons.close_rounded),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(podcastMini, findsNothing);
  });

  testWidgets(
      'Songs download-list button and Album/Playlist download icons auto-add items to Library',
      (WidgetTester tester) async {
    final state = DundaStateController.instance;

    // 1. Songs screen: tap Download List icon -> all visible songs downloaded & in Library
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibrarySongsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    state.removeSongFromLibrary('Ku Wire');
    expect(state.isSongDownloaded('Ku Wire'), isFalse);
    expect(state.isSongInLibrary('Ku Wire'), isFalse);

    await tester.tap(find.byKey(const Key('songs_download_list_button')));
    await tester.pumpAndSettle();

    expect(state.isSongDownloaded('Aweah'), isTrue);
    expect(state.isSongDownloaded('Ku Wire'), isTrue);
    expect(state.isSongInLibrary('Ku Wire'), isTrue);
    expect(state.isSongDownloaded('Lover'), isTrue);

    // 2. Album detail: downloading an unsaved release automatically adds album & tracks to Library
    final release = DundaAlbumData.forRelease(
      title: 'Test Single',
      artist: 'Chile One',
      imageUrl: '',
    );
    expect(state.isAlbumInLibrary(release.id), isFalse);
    expect(state.isAlbumDownloaded(release.id), isFalse);

    await tester.pumpWidget(
      MaterialApp(
        home: DundaAlbumDetailScreen(album: release),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album_download_button')));
    await tester.pumpAndSettle();

    expect(state.isAlbumDownloaded(release.id), isTrue);
    expect(state.isAlbumInLibrary(release.id), isTrue);
    expect(state.isSongDownloaded('Test Single'), isTrue);
    expect(state.isSongInLibrary('Test Single'), isTrue);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // 3. Playlist screen: downloading a non-library playlist automatically adds it to Library
    expect(state.isPlaylistInLibrary('drive_time_mix'), isFalse);
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibraryPlaylistsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final driveTimeDownloadBtn =
        find.byKey(const Key('playlist_download_drive_time_mix'));
    expect(driveTimeDownloadBtn, findsOneWidget);
    await Scrollable.ensureVisible(
      tester.element(driveTimeDownloadBtn),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(driveTimeDownloadBtn);
    await tester.pumpAndSettle();

    expect(state.isPlaylistDownloaded('drive_time_mix'), isTrue);
    expect(state.isPlaylistInLibrary('drive_time_mix'), isTrue);
  });

  testWidgets(
      'Settings Edit Profile, Creator Catalog, interactive Payment Checkout, no MoMo Tip, and Song Recognition Result UI',
      (WidgetTester tester) async {
    // 1. Artist Profile no longer contains any Tip MoMo UI & opens Creator Catalog on See All 42
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaArtistProfileScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tip MoMo'), findsNothing);

    await Scrollable.ensureVisible(
      tester.element(find.text('See All 42')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('See All 42'));
    await tester.pumpAndSettle();
    expect(find.byType(DundaCreatorCatalogScreen), findsOneWidget);
    expect(find.text('Yo Maps • Popular Tracks'), findsWidgets);

    // 2. Settings contains Edit Profile & Account Management and persists edits
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile & Account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit_profile_button')));
    await tester.pumpAndSettle();

    expect(find.byType(DundaEditProfileScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('edit_profile_name_field')),
      'Chileshe Kunda',
    );
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save_profile_changes_button')));
    await tester.pumpAndSettle();

    expect(find.text('Chileshe Kunda'), findsAtLeastNWidgets(1));

    // 3. Interactive payment checkout: Phone Number -> Confirmation -> Receipt
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaSubscriptionScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await Scrollable.ensureVisible(
      tester.element(find.text('30-Day Dunda Plus')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('30-Day Dunda Plus'));
    await tester.pumpAndSettle();

    await Scrollable.ensureVisible(
      tester.element(find.text('Switch to Selected Plan')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to Selected Plan'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Details'), findsOneWidget);
    await tester.tap(find.byKey(const Key('checkout_continue_button')));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Payment'), findsOneWidget);
    await tester.tap(find.byKey(const Key('checkout_confirm_pay_button')));
    await tester.pumpAndSettle();

    expect(find.text('Payment Confirmed'), findsOneWidget);
    expect(find.text('Payment Receipt'), findsOneWidget);
    expect(DundaStateController.instance.activePassName, '30-Day Dunda Plus');

    await tester.tap(find.byKey(const Key('checkout_done_button')));
    await tester.pumpAndSettle();

    // 4. Explore Song Recognition ("Find That Song") opens result UI card
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaExploreScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.graphic_eq_rounded).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('98% AUDIO MATCH'), findsOneWidget);
    expect(find.text('Play Track'), findsOneWidget);
    expect(find.text('Open Release'), findsOneWidget);
    expect(find.text('Listen Again'), findsOneWidget);
  });

  testWidgets(
      'Section 3 Polish: Home search & alerts, Music Player Sleep Timer / EQ / Queue / Add-to-Playlist, Playlist Editor, and Live ThemeMode',
      (WidgetTester tester) async {
    final state = DundaStateController.instance;

    // 1. Home header has quick Search & Notifications actions (no profile logo)
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaHomeScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const Key('home_search_button')), findsOneWidget);
    expect(find.byKey(const Key('home_notifications_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_search_button')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Search Dunda'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('home_search_input')),
      'Fwedede',
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Fwedede'), findsWidgets);

    Navigator.of(tester.element(find.text('Search Dunda'))).pop();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('home_notifications_button')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Notifications & Release Radar'), findsOneWidget);
    expect(find.text('NEW DROP'), findsOneWidget);
    Navigator.of(tester.element(find.text('Notifications & Release Radar')))
        .pop();
    await tester.pump(const Duration(milliseconds: 300));

    // 2. Music Player Sleep Timer, Equalizer, Up Next Queue reorder/remove & Add to Playlist
    state.addToQueue('Chibelesha');
    state.addToQueue('Never Fold');

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaMusicPlayerScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Sleep Timer
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('player_sleep_timer_button'))),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('player_sleep_timer_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byKey(const Key('sleep_option_30_min')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(state.sleepTimerLabel, '30 min');
    expect(find.text('Sleep • 30 min'), findsOneWidget);

    // Equalizer
    await tester.tap(find.byKey(const Key('player_eq_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byKey(const Key('eq_preset_Vocal_Clarity')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(state.eqPreset, 'Vocal Clarity');
    Navigator.of(tester.element(find.text('Equalizer & Audio Output'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('EQ • Vocal Clarity'), findsOneWidget);

    // Add to Playlist -> Create custom playlist & add
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('player_add_to_playlist_button'))),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('player_add_to_playlist_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Add to Playlist'), findsWidgets);
    await tester.tap(find.byKey(const Key('add_to_playlist_create_toggle')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(
      find.byKey(const Key('new_playlist_inline_field')),
      'Commute Gems',
    );
    await tester.tap(find.byKey(const Key('confirm_create_and_add_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(state.customPlaylists.length, 1);
    expect(state.customPlaylists.first.title, 'Commute Gems');

    // Switch to Up Next Queue & test reorder + remove
    await Scrollable.ensureVisible(
      tester.element(find.textContaining('Up Next').first),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.textContaining('Up Next').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Up Next Queue (2)'), findsOneWidget);

    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('queue_move_up_1'))),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('queue_move_up_1')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(state.queuedSongTitles.first, 'Never Fold');

    await tester.tap(find.byKey(const Key('queue_remove_0')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Up Next Queue (1)'), findsOneWidget);

    // 3. Playlist Library shows persisted custom playlist & Playlist Detail supports Edit/Reorder/Remove
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaLibraryPlaylistsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Commute Gems'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: DundaPlaylistDetailScreen(playlist: DundaPlaylistData.catalog.first),
      ),
    );
    await tester.pumpAndSettle();
    final initialCount = DundaPlaylistData.catalog.first.tracks.length;
    expect(find.text('Songs • $initialCount'), findsOneWidget);

    await tester.tap(find.byKey(const Key('playlist_edit_mode_button')));
    await tester.pumpAndSettle();
    final firstTrackId = DundaPlaylistData.catalog.first.tracks.first.id;
    final removeBtn = find.byKey(Key('remove_playlist_track_$firstTrackId'));
    await Scrollable.ensureVisible(
      tester.element(removeBtn),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Songs • ${initialCount - 1}'), findsOneWidget);

    // 4. Live ThemeMode selector in Settings updates global state
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final darkChip = find.byKey(const Key('theme_mode_dark'));
    await Scrollable.ensureVisible(
      tester.element(darkChip),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(darkChip);
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.dark);
  });

  testWidgets(
      'Song download icons align on the exact same vertical column regardless of whether the + library icon is visible',
      (WidgetTester tester) async {
    final album = DundaAlbumData.catalog.first;
    // Save only track 0 so track 0 hides '+' while track 1 shows '+'
    DundaStateController.instance.addSongToLibrary(album.tracks[0].title);

    await tester.pumpWidget(
      MaterialApp(
        home: DundaAlbumDetailScreen(album: album),
      ),
    );
    await tester.pumpAndSettle();

    // Index 0 is the header download icon; indices 1..N are song row icons.
    final rowIcons = find.byType(DownloadOfflineIcon);
    expect(rowIcons, findsAtLeastNWidgets(3));
    final track0Dx = tester.getCenter(rowIcons.at(1)).dx;
    final track1Dx = tester.getCenter(rowIcons.at(2)).dx;
    expect(track0Dx, equals(track1Dx));

    // Also verify Creator Catalog song rows align identically
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: DundaCreatorCatalogScreen(
          title: 'Mixed Saved & Unsaved',
          entries: [
            DundaCatalogEntry(
              title: album.tracks[0].title,
              subtitle: album.artist,
              imageUrl: album.imageUrl,
            ),
            const DundaCatalogEntry(
              title: 'Unsaved Track 99',
              subtitle: 'Yo Maps',
              imageUrl: '',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final catalogIcons = find.byType(DownloadOfflineIcon);
    expect(catalogIcons, findsNWidgets(2));
    expect(
      tester.getCenter(catalogIcons.at(0)).dx,
      equals(tester.getCenter(catalogIcons.at(1)).dx),
    );
  });

  testWidgets(
      'Now Playing download icon shows circular progress, completes full ring, then disappears',
      (WidgetTester tester) async {
    final state = DundaStateController.instance;
    final title = state.currentTrack.title;
    expect(state.isSongDownloaded(title), isFalse);

    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final downloadBtn = find.byKey(const Key('now_playing_download_button'));
    expect(downloadBtn, findsOneWidget);

    await tester.tap(downloadBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 420));

    // Mid-download: progress indicator wraps around the icon (0 < value < 1)
    final midRingFinder = find.descendant(
      of: find.byKey(const Key('now_playing_download_progress')),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(midRingFinder, findsOneWidget);
    final midRing = tester.widget<CircularProgressIndicator>(midRingFinder);
    expect(midRing.value, greaterThan(0.0));
    expect(midRing.value, lessThan(1.0));

    // Advance past 850ms to hit completion full ring (1.0)
    await tester.pump(const Duration(milliseconds: 500));
    final fullRingFinder = find.descendant(
      of: find.byKey(const Key('now_playing_download_progress')),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(fullRingFinder, findsOneWidget);
    final fullRing = tester.widget<CircularProgressIndicator>(fullRingFinder);
    expect(fullRing.value, equals(1.0));
    expect(state.isSongDownloaded(title), isTrue);
    expect(state.isSongInLibrary(title), isTrue);

    // After brief completion flash (~280ms), icon disappears completely
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('now_playing_download_button')), findsNothing);
  });

  testWidgets(
      'Radio and Podcast full-screen players support horizontal artwork swipe for next & previous',
      (WidgetTester tester) async {
    await RadioAudioController.instance.stop();
    RadioApiService.clearCache();

    // 1. Radio Player horizontal swipe next & previous
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioStationScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('LIVE RADIO'), findsAtLeastNWidgets(1));
    final radioPager = find.byKey(const Key('radio_artwork_pageview'));
    expect(radioPager, findsOneWidget);

    await tester.fling(radioPager, const Offset(-320, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOT 87.7 FM'), findsAtLeastNWidgets(1));

    await tester.fling(radioPager, const Offset(320, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LIVE RADIO'), findsAtLeastNWidgets(1));

    // 2. Podcast Player horizontal swipe next & previous
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaPodcastPlayerScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Ep. 146:'), findsOneWidget);
    final podcastPager = find.byKey(const Key('podcast_artwork_pageview'));
    expect(podcastPager, findsOneWidget);

    await tester.fling(podcastPager, const Offset(-320, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Ep. 145:'), findsOneWidget);

    await tester.fling(podcastPager, const Offset(320, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Ep. 146:'), findsOneWidget);
  });

  testWidgets(
      'Adaptive DundaPalette transforms DundaApp cleanly between Light and Obsidian Dark modes',
      (WidgetTester tester) async {
    final state = DundaStateController.instance;
    state.setThemeMode(ThemeMode.light);

    await tester.pumpWidget(const DundaApp());
    await tester.pump(const Duration(milliseconds: 300));

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(lightScaffold.backgroundColor, equals(DundaColors.surface));

    state.setThemeMode(ThemeMode.dark);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(darkScaffold.backgroundColor, equals(DundaDarkColors.surface));
  });

  testWidgets(
      'RadioApiService and DundaRadioScreen dynamically load newly added Cloudflare DB stations and categories without code changes',
      (WidgetTester tester) async {
    RadioApiService.clearCache();

    // Simulate newly added database rows & categories from Cloudflare /radio
    const rawDbPayload = '''
    {
      "RADIO_CATEGORIES": ["Sports", "Amapiano", "Gospel"],
      "RADIO_STATIONS": [
        {
          "id": "st_old",
          "station_name": "Lusaka Vibes",
          "freq": "99.1 FM",
          "category": "Gospel",
          "stream_url": "https://stream.example.com/lusaka.mp3",
          "rating": "4.6",
          "featured": 0,
          "enabled": 1,
          "created_at": "2025-01-10T08:00:00Z"
        },
        {
          "id": "st_new_multi",
          "name": "MatchDay Sports Live",
          "frequency": "104.5 FM",
          "categories": ["Sports", "Amapiano"],
          "streamUrl": "https://stream.example.com/sports.mp3",
          "imageUrl": "/logos/sports.png",
          "rating": 4.9,
          "isFeatured": 1,
          "disabled": 0,
          "createdAt": "2026-11-21T09:00:00Z"
        },
        {
          "id": "st_disabled",
          "name": "Offline Archived FM",
          "category": "News",
          "status": "disabled"
        }
      ]
    }
    ''';

    final parsed = RadioApiService.parseStations(rawDbPayload);
    final explicitCats = RadioApiService.parseCategories(rawDbPayload);

    expect(parsed.length, 2);
    expect(parsed.any((s) => s.id == 'st_disabled'), isFalse);

    final matchDay = parsed.firstWhere((s) => s.id == 'st_new_multi');
    expect(matchDay.categories, containsAll(['Sports', 'Amapiano']));
    expect(matchDay.isFeatured, isTrue);
    expect(
      matchDay.imageUrl,
      equals('${RadioApiService.defaultBaseUrl}/logos/sports.png'),
    );

    final recent = RadioApiService.recentlyAddedFor(parsed);
    expect(recent.first.id, 'st_new_multi');

    RadioApiService.saveCachedStations(parsed, categories: explicitCats);

    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Dynamically populated categories and recently added station appear automatically
    expect(find.text('Sports'), findsWidgets);
    expect(find.text('Amapiano'), findsWidgets);
    expect(find.text('MatchDay Sports Live'), findsWidgets);
    expect(find.byKey(const Key('radio_refresh_button')), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -480));
    await tester.pump();
    expect(find.text('RECENTLY ADDED'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 260));
    await tester.pump(const Duration(milliseconds: 200));

    // Selecting newly added category 'Amapiano' filters to matching multi-category station
    await tester.tap(find.text('Amapiano').first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await tester.pump();

    expect(find.text('AMAPIANO (1)'), findsOneWidget);
    expect(find.text('MatchDay Sports Live'), findsWidgets);
  });

  test('RadioApiService parses both RADIO_STATIONS export and radio.json Radio-Browser schemas accurately', () {
    // 1. Firestore/Cloudflare RADIO_STATIONS export schema (including wrapped newlines, lowercase category, localhost logoUrl)
    const exportPayload = '''
    {
      "radio-stations": [
        {
          "document ID": "aasdFfEZMjUZirDZvFCU",
          "name": "Zimpapers Radio",
          "logoUrl": "http://localhost:3000/assets/images/radio_logos/zimpapers.webp",
          "url": "https://playerservices.streamtheworld.com/api/livestream-redirect/ZIM_SC",
          "category": "music",
          "country": "Zimbabwe ",
          "language": "English",
          "rating": 4,
          "isKidsFriendly": False,
          "disabled": False
        },
        {
          "document ID": "top40_wrapped",
          "name": "987FM",
          "logoUrl": "assets/images/radio_logos/gold
905.webp",
          "url": "https://playerservices.streamtheworld.com/api/livestream-redirect/987FM_SC",
          "category": "Top
40",
          "country": "New
Zealand",
          "language": "",
          "disabled": false
        }
      ]
    }
    ''';

    final exportStations = RadioApiService.parseStations(exportPayload);
    expect(exportStations.length, 2);

    final zimpapers = exportStations[0];
    expect(zimpapers.id, 'aasdFfEZMjUZirDZvFCU');
    expect(zimpapers.category, 'Music');
    expect(zimpapers.subtitle, 'Music • English');
    expect(zimpapers.imageUrl, 'assets/images/radio_logos/zimpapers.webp');

    final top40 = exportStations[1];
    expect(top40.category, 'Top 40');
    expect(top40.imageUrl, 'assets/images/radio_logos/gold 905.webp');
    expect(top40.subtitle, 'Top 40 • New Zealand');

    // 2. Radio-Browser (`lib/radio.json`) schema (stationuuid, leading tab name, url_resolved vs .pls, favicon, empty language, tags, lastcheckok)
    const radioBrowserPayload = '''
    [
      {
        "stationuuid": "9624b040-0601-11e8-ae97-52543be04c81",
        "name": "\\tBlasmusikradio mit Bernd",
        "url": "http://67.249.184.45:8015/listen.pls",
        "url_resolved": "http://67.249.184.45:8015/",
        "favicon": "https://cdn.example.com/blasmusik.png",
        "tags": "92.3 fm,blasmusik,folk,marsch,polka,more-tag",
        "country": "Austria",
        "language": "",
        "lastchangetime_iso8601": "2026-10-15T12:30:00Z",
        "lastcheckok": 1
      },
      {
        "stationuuid": "dead-stream-row",
        "name": "Dead Offline FM",
        "url": "http://dead.example.com/stream",
        "tags": "pop",
        "lastcheckok": 0
      }
    ]
    ''';

    final rbStations = RadioApiService.parseStations(radioBrowserPayload);
    expect(rbStations.length, 1);

    final bernd = rbStations.first;
    expect(bernd.id, '9624b040-0601-11e8-ae97-52543be04c81');
    expect(bernd.name, 'Blasmusikradio mit Bernd');
    expect(bernd.streamUrl, 'http://67.249.184.45:8015/');
    expect(bernd.imageUrl, 'https://cdn.example.com/blasmusik.png');
    expect(bernd.categories, ['Blasmusik', 'Folk', 'Marsch']);
    expect(bernd.subtitle, 'Blasmusik • Austria');
    expect(bernd.createdAt, isNotNull);
  });

  test('RadioAudioController pause & resume reconnects to live stream feed instead of resuming stale buffer', () async {
    final audio = RadioAudioController.instance;
    await audio.stop();

    const station = RadioStationModel(
      id: 'live-1',
      name: 'Live FM',
      frequency: '98.7 FM',
      subtitle: 'Pop & Hits',
      imageUrl: '',
      streamUrl: 'https://stream.example.com/live.mp3',
    );

    final baselineReconnects = audio.liveReconnectCount;
    await audio.play(station, const [station]);
    expect(audio.state.isPlaying, isTrue);
    expect(audio.state.currentStation?.id, 'live-1');

    // Pausing drops playback while retaining the active station
    await audio.pause();
    expect(audio.state.isPlaying, isFalse);
    expect(audio.state.currentStation?.id, 'live-1');

    // Resuming reconnects directly to the live feed
    await audio.resume();
    expect(audio.state.isPlaying, isTrue);
    expect(audio.liveReconnectCount, equals(baselineReconnects + 1));

    // Toggle also pauses cleanly and reconnects live on next toggle
    audio.togglePlayPause();
    expect(audio.state.isPlaying, isFalse);
    audio.togglePlayPause();
    expect(audio.state.isPlaying, isTrue);
    expect(audio.liveReconnectCount, equals(baselineReconnects + 2));

    await audio.stop();
  });

  testWidgets(
      'Now Playing removes sliding bubbles and keeps Music/Podcast/Radio separate; Library displays Podcast & Radio data',
      (WidgetTester tester) async {
    DundaStateController.instance.resetToDefaults();
    await RadioAudioController.instance.stop();

    // 1. Music Now Playing: no 98.9 FM Live, no Radio mention, and no sliding dot bubbles
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('98.9 FM Live'), findsNothing);
    expect(find.textContaining('Live Radio FM'), findsNothing);

    // Check Track 2 (Petticoat) uses music metadata instead of '98.9 FM Live'
    DundaStateController.instance.selectTrackByIndex(2);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('98.9'), findsNothing);
    expect(find.text('Zed Hip-Hop • Studio Cut'), findsOneWidget);

    // 2. Library includes Podcasts & Radio sections and quick categories
    RadioFavoritesController.instance.clear();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const DundaLibraryScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Podcasts'), findsOneWidget);
    expect(find.text('Radio'), findsOneWidget);
    expect(find.byKey(const Key('library_podcasts_section')), findsOneWidget);
    expect(find.byKey(const Key('library_radio_section')), findsOneWidget);
    expect(find.text('SAVED PODCASTS'), findsOneWidget);
    expect(find.text('That Zed Podcast'), findsOneWidget);
    expect(find.text('RADIO STATIONS'), findsOneWidget);
  });

  test('RadioApiService parses malformed live Cloudflare payload with missing brace and Python booleans', () {
    const malformedLivePayload =
        '{"radio-stations":[{"document ID":"cZRDzoC98shFE9AzoxfZ","name":"Capitalk 100.4FM","logoUrl":"http://localhost:3000/assets/images/radio_logos/capital_fm12.webp","url":"https://edge.iono.fm/xice/162_medium.aac","category":"Music","country":"Zimbabwe ","language":"English","rating":3,"isKidsFriendly":True,"isExplicit":false,"disabled":false},"document ID":"cZRDzoC982DFE9AzoxfZ","name":"NPR News","logoUrl":"http://localhost:3000/assets/images/radio_logos/nprnews.webp","url":"https://npr-ice.streamguys1.com/live.mp3","category":"News","country":"USA","language":"English","rating":3,"isKidsFriendly":false,"isExplicit":false,"disabled":false}]}';

    final stations = RadioApiService.parseStations(malformedLivePayload);
    expect(stations.length, 2);
    expect(stations[0].name, 'Capitalk 100.4FM');
    expect(stations[1].id, 'cZRDzoC982DFE9AzoxfZ');
    expect(stations[1].name, 'NPR News');
  });
}
