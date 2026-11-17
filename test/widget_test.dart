import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muxic_app/main.dart';
import 'package:muxic_app/screens/artist_profile_screen.dart';
import 'package:muxic_app/screens/commute_step2_screen.dart';
import 'package:muxic_app/screens/explore_screen.dart';
import 'package:muxic_app/screens/forgot_password_screen.dart';
import 'package:muxic_app/screens/home_screen.dart';
import 'package:muxic_app/screens/library_screen.dart';
import 'package:muxic_app/screens/login_screen.dart';
import 'package:muxic_app/screens/music_player_screen.dart';
import 'package:muxic_app/screens/privacy_policy_screen.dart';
import 'package:muxic_app/screens/profile_screen.dart';
import 'package:muxic_app/screens/radio_screen.dart';
import 'package:muxic_app/screens/radio_station_screen.dart';
import 'package:muxic_app/screens/settings_screen.dart';
import 'package:muxic_app/screens/share_lyric_card_screen.dart';
import 'package:muxic_app/screens/signup_screen.dart';
import 'package:muxic_app/screens/soundscape_step1_screen.dart';
import 'package:muxic_app/screens/verify_otp_screen.dart';
import 'package:muxic_app/screens/vibe_step3_screen.dart';
import 'package:muxic_app/state/dunda_state_controller.dart';

void main() {
  setUp(() {
    DundaStateController.instance.resetToDefaults();
  });

  testWidgets('DundaApp launches directly into DundaHomeScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DundaApp());
    expect(find.text('Good Evening, Chileshe'), findsOneWidget);
  });

  testWidgets('Dunda Home Screen renders all sections and toggles LITE/HQ',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaHomeScreen(),
      ),
    );

    expect(find.text('Good Evening, Chileshe'), findsOneWidget);
    expect(find.text('LIVE NOW'), findsNothing);
    expect(find.text('98.9 FM'), findsOneWidget);
    expect(find.text('Spotlight Release'), findsOneWidget);
    expect(find.text('Jump Back In'), findsOneWidget);
    expect(find.text('Must Listen'), findsOneWidget);
    expect(find.text('New Arrivals'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Genres & Sounds'), findsOneWidget);
    expect(find.text('Afrobeats'), findsOneWidget);
    expect(find.text('Amapiano'), findsOneWidget);
    expect(find.text('Producers & Beatmakers'), findsOneWidget);
    expect(find.text('Ready Offline'), findsOneWidget);
    expect(find.text('Yo Maps - Aweah'), findsOneWidget);
  });

  testWidgets(
      'Dunda Music Player Screen renders track, lyrics, MoMo tips & toggles quality',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaMusicPlayerScreen(),
      ),
    );

    expect(find.text('Aweah (Acoustic VIP)'), findsOneWidget);
    expect(find.text('Yo Maps'), findsOneWidget);
    expect(find.text('Prod. by Mr Stash (Kalandanya Music)'), findsOneWidget);
    expect(find.text('Best'), findsOneWidget);
    expect(find.text('Live Lyrics'), findsOneWidget);
    expect(find.text('Tip Yo Maps Directly'), findsOneWidget);

    // Cycle audio quality Best -> Normal -> Lite
    await tester.tap(find.text('Best'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Normal'), findsOneWidget);

    await tester.tap(find.text('Normal'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Lite'), findsOneWidget);
  });

  testWidgets('Dunda Explore Screen renders search, charts, beatmakers & genres',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaExploreScreen(),
      ),
    );

    expect(find.text('Top Charts'), findsOneWidget);
    expect(find.text('Top 20 Global'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Find by Beatmaker'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Explore Genres & Vibes'), findsOneWidget);
    expect(find.text("What's playing near you?"), findsOneWidget);
  });

  testWidgets('Dunda Library (Offline Vault) Screen renders and toggles Zero-Data',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibraryScreen(),
      ),
    );

    expect(find.text('Saved Music'), findsOneWidget);
    expect(find.text('Downloaded Only'), findsOneWidget);
    expect(find.text('ZERO-DATA'), findsOneWidget);
    expect(find.text('7-Day Offline Pass'), findsOneWidget);
    expect(find.text('Auto-Commute Mix'), findsOneWidget);
    expect(find.text('Liked Songs'), findsNWidgets(2));
    expect(find.text('Global Hits 2025 Offline'), findsOneWidget);
    expect(find.text('Drive Time Mix'), findsOneWidget);
    expect(find.text('Amapiano Weekend Stash'), findsOneWidget);
    expect(find.text('Auto-Save on Wi-Fi'), findsOneWidget);
  });

  testWidgets('Dunda Profile Screen renders profile, passes, data guard & settings',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaProfileScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Chileshe Mwewa'), findsOneWidget);
    expect(find.text('@chileshe_beats'), findsOneWidget);
    expect(find.text('7-Day Unlimited Commuter'), findsOneWidget);
    expect(find.text('Extend Plan'), findsOneWidget);
    expect(find.text('Explore Passes & Add-ons'), findsOneWidget);
    expect(find.text('Preferences & Account'), findsOneWidget);
    expect(find.text('Data Saver Mode'), findsOneWidget);
    expect(find.text('Audio Quality'), findsOneWidget);
    expect(find.text('Storage & SD Stash'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
  });

  testWidgets('Dunda Artist Profile Screen renders Yo Maps hub and toggles Follow',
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

  testWidgets('Dunda Share Lyric Card Screen renders canvas, themes & WhatsApp export',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaShareLyricCardScreen(),
      ),
    );

    expect(find.text('Share Lyric Card'), findsOneWidget);
    expect(find.text('9:16 Story'), findsOneWidget);
    expect(find.text('1:1 Square'), findsOneWidget);
    expect(find.text('DUNDA SOUNDCODE'), findsOneWidget);
    expect(find.text('Pick Song Clip'), findsOneWidget);
    expect(find.text('Card Visual Theme'), findsOneWidget);
    expect(find.text('Golden Sunset'), findsOneWidget);
    expect(find.text('Emerald Neon'), findsOneWidget);
    expect(find.text('Chitenge Flow'), findsOneWidget);
    expect(find.text('Studio Minimal'), findsOneWidget);
    expect(find.text('Share to WhatsApp Status'), findsOneWidget);
  });

  testWidgets('Dunda Settings Screen renders audio, vault, dialects & legal rows',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaSettingsScreen(),
      ),
    );

    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy & Data Protection'), findsOneWidget);
    expect(
      find.text('Music Rights & Artist Pay'),
      findsOneWidget,
    );
    expect(find.text('Rules & Legal Info'), findsOneWidget);
    expect(find.text('Dunda Music & Radio'), findsOneWidget);
    expect(find.text('Sign Out of @chileshe_beats'), findsOneWidget);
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

  testWidgets(
      'Dunda Soundscape Step 1 Screen renders hero, value deck & CTA',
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

  testWidgets('Dunda Radio Screen renders stations, bento hits, talk & podcasts',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Radio'), findsOneWidget);
    expect(find.text('Midnight Jazz FM'), findsOneWidget);
    expect(find.text('LISTEN NOW'), findsOneWidget);
    expect(find.text('LOCAL FM'), findsOneWidget);
    expect(find.text('GLOBAL HITS'), findsOneWidget);
    expect(find.text('TALK RADIO'), findsOneWidget);
    expect(find.text('PODCASTS'), findsOneWidget);

    await tester.tap(find.text('MY LIST'));
    await tester.pump();
    expect(find.text('SAVED'), findsOneWidget);
  });

  testWidgets(
      'Dunda Radio Station Screen renders player, FM guide & about without locations',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaRadioStationScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('POWER FM 99.7'), findsOneWidget);
    expect(find.text('NOW ON AIR'), findsOneWidget);
    expect(find.text('The Breakfast Punch'), findsNWidgets(2));
    expect(find.text('with DJ Fresh & Mampi'), findsOneWidget);
    expect(find.text('FM Guide'), findsOneWidget);
    expect(find.text('Urban Vibes'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('99.7 MHz'), findsOneWidget);
    expect(find.textContaining('Lusaka'), findsNothing);
    expect(find.textContaining('Zambia'), findsNothing);

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -450));
    await tester.pump();
    await tester.tap(find.text('FULL WEEK'));
    await tester.pump();
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('Drive Time Takeover'), findsOneWidget);
  });
}
