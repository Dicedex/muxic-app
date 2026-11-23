import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'previews.dart';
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
  runApp(const DundaPreviewApp());
}

class _PreviewScreenConfig {
  final String id;
  final String label;
  final String route;
  final IconData icon;
  final WidgetBuilder builder;

  const _PreviewScreenConfig({
    required this.id,
    required this.label,
    required this.route,
    required this.icon,
    required this.builder,
  });
}

class DundaPreviewApp extends StatefulWidget {
  const DundaPreviewApp({super.key});

  @override
  State<DundaPreviewApp> createState() => _DundaPreviewAppState();
}

class _DundaPreviewAppState extends State<DundaPreviewApp> {
  int _selectedIndex = 0;
  bool _useMobileFrame = false;
  bool _showGalleryMode = false;
  bool _showPreviewToolbar = true;

  static final List<_PreviewScreenConfig> _screens = [
    _PreviewScreenConfig(
      id: 'home',
      label: '2. Home',
      route: '/home',
      icon: Icons.radio_outlined,
      builder: (_) => const DundaHomeScreen(),
    ),
    _PreviewScreenConfig(
      id: 'player',
      label: '4. Music Player',
      route: '/player',
      icon: Icons.album_rounded,
      builder: (_) => const DundaMusicPlayerScreen(),
    ),
    _PreviewScreenConfig(
      id: 'explore',
      label: '5. Explore',
      route: '/explore',
      icon: Icons.travel_explore_rounded,
      builder: (_) => const DundaExploreScreen(),
    ),
    _PreviewScreenConfig(
      id: 'library',
      label: '6. Library (Vault)',
      route: '/library',
      icon: Icons.waves_rounded,
      builder: (_) => const DundaLibraryScreen(),
    ),
    _PreviewScreenConfig(
      id: 'profile',
      label: '7. Profile & Passes',
      route: '/profile',
      icon: Icons.account_balance_wallet_outlined,
      builder: (_) => const DundaProfileScreen(),
    ),
    _PreviewScreenConfig(
      id: 'artist',
      label: '8. Artist Hub (Yo Maps)',
      route: '/artist',
      icon: Icons.verified_rounded,
      builder: (_) => const DundaArtistProfileScreen(),
    ),
    _PreviewScreenConfig(
      id: 'settings',
      label: '10. Settings & Legal',
      route: '/settings',
      icon: Icons.tune_rounded,
      builder: (_) => const DundaSettingsScreen(),
    ),
    _PreviewScreenConfig(
      id: 'privacy_policy',
      label: '11. Privacy & Data Protection',
      route: '/privacy-policy',
      icon: Icons.verified_user_rounded,
      builder: (_) => const DundaPrivacyPolicyScreen(),
    ),
    _PreviewScreenConfig(
      id: 'forgot_password',
      label: '12. Forgot Password',
      route: '/forgot-password',
      icon: Icons.lock_reset_rounded,
      builder: (_) => const DundaForgotPasswordScreen(),
    ),
    _PreviewScreenConfig(
      id: 'login',
      label: '13. Welcome Back (Sign In)',
      route: '/login',
      icon: Icons.login_rounded,
      builder: (_) => const DundaLoginScreen(),
    ),
    _PreviewScreenConfig(
      id: 'signup',
      label: '14. Create Account (Sign Up)',
      route: '/signup',
      icon: Icons.person_add_alt_1_rounded,
      builder: (_) => const DundaSignupScreen(),
    ),
    _PreviewScreenConfig(
      id: 'vibe_step3',
      label: '15. Vibe Picker (Step 3/3)',
      route: '/onboarding-step3',
      icon: Icons.bolt_rounded,
      builder: (_) => const DundaVibeStep3Screen(),
    ),
    _PreviewScreenConfig(
      id: 'commute_step2',
      label: '16. Commuter Setup (Step 2/3)',
      route: '/onboarding-step2',
      icon: Icons.directions_bus_rounded,
      builder: (_) => const DundaCommuteStep2Screen(),
    ),
    _PreviewScreenConfig(
      id: 'soundscape_step1',
      label: '17. Soundscape (Step 1/3)',
      route: '/onboarding-step1',
      icon: Icons.graphic_eq_rounded,
      builder: (_) => const DundaSoundscapeStep1Screen(),
    ),
    _PreviewScreenConfig(
      id: 'verify_otp',
      label: '18. Verify OTP',
      route: '/verify-otp',
      icon: Icons.verified_user_outlined,
      builder: (_) => const DundaVerifyOtpScreen(),
    ),
    _PreviewScreenConfig(
      id: 'radio',
      label: '19. Radio Hub',
      route: '/radio',
      icon: Icons.radio_rounded,
      builder: (_) => const DundaRadioScreen(),
    ),
    _PreviewScreenConfig(
      id: 'radio_station',
      label: '20. Radio Station',
      route: '/radio-station',
      icon: Icons.cell_tower_rounded,
      builder: (_) => const DundaRadioStationScreen(),
    ),
  ];

  void _selectPrevScreen() {
    setState(() {
      _showGalleryMode = false;
      _selectedIndex =
          (_selectedIndex - 1 + _screens.length) % _screens.length;
    });
  }

  void _selectNextScreen() {
    setState(() {
      _showGalleryMode = false;
      _selectedIndex = (_selectedIndex + 1) % _screens.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dunda Preview Workbench (18 Screens)',
      debugShowCheckedModeBanner: false,
      theme: buildDundaTheme(
        scaffoldBackgroundColor: DundaColors.surfaceContainerLowest,
      ),
      darkTheme: buildDundaDarkTheme(
        scaffoldBackgroundColor: DundaDarkColors.surfaceContainerLowest,
      ),
      themeMode: ThemeMode.system,
      home: Scaffold(
        backgroundColor: DundaColors.surfaceContainerLowest,
        body: Column(
          children: [
            if (_showPreviewToolbar) _buildPreviewToolbar(),
            Expanded(
              child: _showGalleryMode
                  ? const DundaAllScreensGalleryPreview()
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 500;
                        final activeScreen = AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: MaterialApp(
                            key: ValueKey<String>(_screens[_selectedIndex].id),
                            debugShowCheckedModeBanner: false,
                            theme: buildDundaTheme(),
                            home: Builder(
                              builder: _screens[_selectedIndex].builder,
                            ),
                          routes: {
                            '/home': (_) => const DundaHomeScreen(),
                            '/explore': (_) => const DundaExploreScreen(),
                            '/library': (_) => const DundaLibraryScreen(),
                            '/library-songs': (_) =>
                                const DundaLibrarySongsScreen(),
                            '/library-albums': (_) =>
                                const DundaLibraryAlbumsScreen(),
                            '/album': (_) => DundaAlbumDetailScreen(
                                album: DundaAlbumData.catalog.first),
                            '/library-artists': (_) =>
                                const DundaLibraryArtistsScreen(),
                            '/library-playlists': (_) =>
                                const DundaLibraryPlaylistsScreen(),
                            '/library-podcasts': (_) =>
                                const DundaLibraryPodcastsScreen(),
                            '/library-radio': (_) =>
                                const DundaLibraryRadioScreen(),
                            '/playlist': (_) => DundaPlaylistDetailScreen(
                                playlist: DundaPlaylistData.catalog.first),
                            '/profile': (_) => const DundaProfileScreen(),
                            '/edit-profile': (_) =>
                                const DundaEditProfileScreen(),
                            '/subscription': (_) =>
                                const DundaSubscriptionScreen(),
                            '/creator-catalog': (_) =>
                                const DundaCreatorCatalogScreen(
                                    title: 'Creator Catalog'),
                            '/artist': (_) =>
                                const DundaArtistProfileScreen(),
                            '/settings': (_) => const DundaSettingsScreen(),
                            '/privacy-policy': (_) =>
                                const DundaPrivacyPolicyScreen(),
                            '/terms-of-service': (_) =>
                                const DundaTermsOfServiceScreen(),
                            '/music-rights': (_) =>
                                const DundaMusicRightsScreen(),
                            '/forgot-password': (_) =>
                                const DundaForgotPasswordScreen(),
                            '/login': (_) => const DundaLoginScreen(),
                            '/signup': (_) => const DundaSignupScreen(),
                            '/verify-otp': (_) => const DundaVerifyOtpScreen(),
                            '/onboarding-step1': (_) =>
                                const DundaSoundscapeStep1Screen(),
                            '/onboarding-step2': (_) =>
                                const DundaCommuteStep2Screen(),
                            '/onboarding-step3': (_) =>
                                const DundaVibeStep3Screen(),
                            '/radio': (_) => const DundaRadioScreen(),
                            '/radio-station': (_) =>
                                const DundaRadioStationScreen(),
                            '/podcasts': (_) => const DundaPodcastScreen(),
                            '/podcast-show': (_) =>
                                const DundaPodcastShowScreen(),
                            '/podcast-player': (_) =>
                                const DundaPodcastPlayerScreen(),
                            '/player': (_) => const DundaMusicPlayerScreen(),
                          },
                          ),
                        );

                        if (!_useMobileFrame || !isWide) {
                          return activeScreen;
                        }

                        // Mobile Device Frame Preview (390x844) on wider screens
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Container(
                              width: 390,
                              height: 844,
                              decoration: BoxDecoration(
                                color: DundaColors.surface,
                                borderRadius: BorderRadius.circular(36),
                                border: Border.all(
                                  color: DundaColors.surfaceContainerHighest,
                                  width: 8,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.65),
                                    blurRadius: 40,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: activeScreen,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: !_showPreviewToolbar
            ? FloatingActionButton.small(
                backgroundColor: DundaColors.primaryContainer,
                foregroundColor: DundaColors.onPrimaryContainer,
                tooltip: 'Show Dunda Preview Bar',
                onPressed: () => setState(() => _showPreviewToolbar = true),
                child: const Icon(Icons.visibility_rounded, size: 18),
              )
            : null,
      ),
    );
  }

  Widget _buildPreviewToolbar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: DundaColors.outlineVariant.withValues(alpha: 0.40),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Brand & Screen Counter
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: DundaColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'DUNDA PREVIEW',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  _showGalleryMode
                      ? 'ALL ${_screens.length}'
                      : '${_selectedIndex + 1}/${_screens.length}',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),

          // Prev / Next Arrows
          IconButton(
            tooltip: 'Previous Screen',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: DundaColors.onSurfaceVariant,
            ),
            onPressed: _selectPrevScreen,
          ),
          IconButton(
            tooltip: 'Next Screen',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: DundaColors.onSurfaceVariant,
            ),
            onPressed: _selectNextScreen,
          ),
          const SizedBox(width: 4),

          // Horizontal Screen Selector Pills
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < _screens.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() {
                        _showGalleryMode = false;
                        _selectedIndex = i;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: (!_showGalleryMode && _selectedIndex == i)
                              ? DundaColors.primaryContainer
                              : DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _screens[i].icon,
                              size: 14,
                              color: (!_showGalleryMode && _selectedIndex == i)
                                  ? DundaColors.onPrimaryContainer
                                  : DundaColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _screens[i].label,
                              style: DundaTypography.labelSm(
                                color:
                                    (!_showGalleryMode && _selectedIndex == i)
                                        ? DundaColors.onPrimaryContainer
                                        : DundaColors.onSurface,
                                fontWeight:
                                    (!_showGalleryMode && _selectedIndex == i)
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Gallery Mode Toggle (Single vs All 11 Side-by-Side)
          IconButton(
            tooltip: _showGalleryMode
                ? 'Single Screen View'
                : 'All 11 Screens Gallery View',
            icon: Icon(
              _showGalleryMode
                  ? Icons.view_carousel_rounded
                  : Icons.grid_view_rounded,
              size: 18,
              color: _showGalleryMode
                  ? DundaColors.secondary
                  : DundaColors.onSurfaceVariant,
            ),
            onPressed: () =>
                setState(() => _showGalleryMode = !_showGalleryMode),
          ),

          // Mobile Frame Toggle
          if (!_showGalleryMode)
            IconButton(
              tooltip: _useMobileFrame
                  ? 'Full Viewport'
                  : 'Mobile Frame (390×844)',
              icon: Icon(
                _useMobileFrame
                    ? Icons.smartphone_rounded
                    : Icons.fullscreen_rounded,
                size: 18,
                color: DundaColors.primary,
              ),
              onPressed: () =>
                  setState(() => _useMobileFrame = !_useMobileFrame),
            ),

          // Hide Toolbar Button
          IconButton(
            tooltip: 'Hide Preview Bar',
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: DundaColors.onSurfaceVariant,
            ),
            onPressed: () => setState(() => _showPreviewToolbar = false),
          ),
        ],
      ),
    );
  }
}
