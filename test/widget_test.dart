import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muxic_app/main.dart';
import 'package:muxic_app/screens/artist_profile_screen.dart';
import 'package:muxic_app/screens/explore_screen.dart';
import 'package:muxic_app/screens/home_screen.dart';
import 'package:muxic_app/screens/library_screen.dart';
import 'package:muxic_app/screens/music_player_screen.dart';
import 'package:muxic_app/screens/now_playing_studio_screen.dart';
import 'package:muxic_app/screens/privacy_policy_screen.dart';
import 'package:muxic_app/screens/profile_screen.dart';
import 'package:muxic_app/screens/settings_screen.dart';
import 'package:muxic_app/screens/share_lyric_card_screen.dart';
import 'package:muxic_app/state/dunda_state_controller.dart';

void main() {
  setUp(() {
    DundaStateController.instance.resetToDefaults();
  });

  testWidgets('Dunda Vibe Picker renders and toggles vibes accurately',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DundaApp());

    // Initial state checks
    expect(find.text('DUNDA'), findsOneWidget);
    expect(find.text('Feel Every Beat. Live & On-Demand.'), findsOneWidget);
    expect(find.text('3-Tap Vibe Picker'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Build My Feed'), findsOneWidget);

    // Tap 'Amapiano' to select a 3rd vibe
    await tester.tap(find.text('Amapiano'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('3'), findsOneWidget);
    expect(find.text('Feed Ready • Launch Dunda'), findsOneWidget);
  });

  testWidgets('Dunda Home Screen renders all sections and toggles LITE/HQ',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaHomeScreen(),
      ),
    );

    expect(find.text('Good Evening, Chileshe'), findsOneWidget);
    expect(find.text('98.9 FM'), findsOneWidget);
    expect(find.text('Spotlight Release'), findsOneWidget);
    expect(find.text('Jump Back In'), findsOneWidget);
    expect(find.text('Producers & Beatmakers'), findsOneWidget);
    expect(find.text('Offline Sync Active'), findsOneWidget);
    expect(find.text('Yo Maps - Aweah'), findsOneWidget);
    expect(find.text('LITE'), findsOneWidget);

    // Toggle Data Saver Pill between LITE and HQ
    await tester.tap(find.text('LITE'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('HQ'), findsNWidgets(2)); // Pill + Mini Player badge
  });

  testWidgets('Dunda Now Playing Studio Screen renders console, tuner & chat',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaNowPlayingStudioScreen(),
      ),
    );

    expect(find.text('Now Playing Studio'), findsOneWidget);
    expect(find.text('Music Mode'), findsOneWidget);
    expect(find.text('48 kbps AAC+'), findsOneWidget);
    expect(find.text('HOT FM LUSAKA'), findsOneWidget);
    expect(find.text('STUDIO MONITOR (L / R)'), findsOneWidget);
    expect(
      find.text('Late Night Drive with Master KG & DJ LBC'),
      findsOneWidget,
    );
    expect(find.text('Chef 187 - Petticoat'), findsOneWidget);
    expect(find.text('Broadcasting Live'), findsOneWidget);
    expect(find.text('Studio Wire'), findsOneWidget);
    expect(find.text('WhatsApp Shoutout'), findsOneWidget);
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
    expect(find.text('FLAC'), findsOneWidget);
    expect(find.text('Live Lyrics'), findsOneWidget);
    expect(find.text('Tip Yo Maps Directly'), findsOneWidget);

    // Cycle audio quality FLAC -> 320k -> 96k Lite
    await tester.tap(find.text('FLAC'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('320k'), findsOneWidget);

    await tester.tap(find.text('320k'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('96k Lite'), findsOneWidget);
  });

  testWidgets('Dunda Explore Screen renders search, charts, beatmakers & genres',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaExploreScreen(),
      ),
    );

    expect(find.text('Live Regional Charts'), findsOneWidget);
    expect(find.text('Top 20 Zambia'), findsOneWidget);
    expect(find.text('Find by Beatmaker'), findsOneWidget);
    expect(find.text('Explore Genres & Vibes'), findsOneWidget);
    expect(find.text("What's playing in Kabwata?"), findsOneWidget);
  });

  testWidgets('Dunda Library (Offline Vault) Screen renders and toggles Zero-Data',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaLibraryScreen(),
      ),
    );

    expect(find.text('Offline Vault'), findsOneWidget);
    expect(find.text('Downloaded Only'), findsOneWidget);
    expect(find.text('ZERO-DATA'), findsOneWidget);
    expect(find.text('7-Day Unlimited Vault'), findsOneWidget);
    expect(find.text('Auto-Commute Mix'), findsOneWidget);
    expect(find.text('Liked Songs Vault'), findsOneWidget);
    expect(find.text('Zed Hits 2025 Offline'), findsOneWidget);
    expect(find.text('Copperbelt Drive Time'), findsOneWidget);
    expect(find.text('Amapiano Weekend Stash'), findsOneWidget);
    expect(find.text('Auto-Cache on Wi-Fi'), findsOneWidget);
  });

  testWidgets('Dunda Profile Screen renders profile, passes, data guard & settings',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaProfileScreen(),
      ),
    );

    expect(find.text('Chileshe Mwewa'), findsOneWidget);
    expect(find.text('@chileshe_zed'), findsOneWidget);
    expect(find.text('7-Day Unlimited Commuter'), findsOneWidget);
    expect(find.text('Micro-Pass Store'), findsOneWidget);
    expect(find.text('24-Hour Party Pass'), findsOneWidget);
    expect(find.text('30-Day VIP Studio Pass'), findsOneWidget);
    expect(find.text('Data Guard & Saver'), findsOneWidget);
    expect(find.text('Artist Boost Impact'), findsOneWidget);
    expect(find.text('Device & Preferences'), findsOneWidget);
    expect(find.text('Log Out of @chileshe_zed'), findsOneWidget);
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
    expect(find.text('Produced Beats Lab'), findsOneWidget);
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
    expect(find.text('Audio Snippet Sync'), findsOneWidget);
    expect(find.text('Card Visual Theme'), findsOneWidget);
    expect(find.text('Lusaka Sunset'), findsOneWidget);
    expect(find.text('Copperbelt Neon'), findsOneWidget);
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
      find.text('Music Licensing & Copyright Clearances'),
      findsOneWidget,
    );
    expect(find.text('Legal & Regulatory Compliance'), findsOneWidget);
    expect(find.text('Dunda Music & Live FM Player'), findsOneWidget);
    expect(find.text('Sign Out of @chileshe_zed'), findsOneWidget);
  });

  testWidgets(
      'Dunda Privacy Policy Screen renders TL;DR, 6 accordions, DPO & statutory controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DundaPrivacyPolicyScreen(),
      ),
    );

    expect(find.text('ACT NO. 3 OF 2021 COMPLIANT'), findsOneWidget);
    expect(find.text('Privacy Policy & Data Protection'), findsOneWidget);
    expect(find.text('EXECUTIVE PRIVACY TL;DR'), findsOneWidget);
    expect(find.text('Zero Data Sale'), findsOneWidget);
    expect(find.text('Zero PIN Storage'), findsOneWidget);
    expect(find.text('SADC Residency'), findsOneWidget);
    expect(find.text('Legal Provisions & Policy'), findsOneWidget);
    expect(find.text('6 Articles'), findsOneWidget);
    expect(find.text('Scope & Zambia Statutory Mandate'), findsOneWidget);
    expect(find.text('Data Categories Collected'), findsOneWidget);
    expect(find.text('Offline Vault & Micro-SD Privacy'), findsOneWidget);
    expect(find.text('Mobile Money & Carrier Zero-Rating'), findsOneWidget);
    expect(find.text('Live Studio FM & Call-In Logs'), findsOneWidget);
    expect(find.text('Your Statutory Consumer Rights'), findsOneWidget);
    expect(find.text('Data Protection Officer (DPO)'), findsOneWidget);
    expect(find.text('dpo@dunda.co.zm'), findsOneWidget);
    expect(find.text('Export My Data Archive (JSON)'), findsOneWidget);
    expect(find.text('Request Purge & Account Deletion'), findsOneWidget);

    // Toggle Section 2 open and verify its content appears
    await tester.tap(find.text('Data Categories Collected'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.textContaining('Dunda NEVER prompts for, transmits, captures'),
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
}
