import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import 'podcast_player_screen.dart';
import 'podcast_show_screen.dart';
import 'radio_station_screen.dart';

/// Dunda — Spotify & Apple Music inspired Library Screen
class DundaLibraryScreen extends StatefulWidget {
  const DundaLibraryScreen({super.key});

  @override
  State<DundaLibraryScreen> createState() => _DundaLibraryScreenState();
}

class _DundaLibraryScreenState extends State<DundaLibraryScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final RadioFavoritesController _radioFavorites =
      RadioFavoritesController.instance;
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';

  static const List<RadioStationModel> _fallbackLibraryStations = [
    RadioStationModel(
      id: 'lib_zimpapers',
      name: 'Zimpapers Radio',
      frequency: 'Music',
      subtitle: 'Music • English',
      imageUrl: 'assets/images/radio_logos/zimpapers.webp',
      streamUrl: '',
      category: 'World & Variety',
      rating: 4.5,
    ),
    RadioStationModel(
      id: 'lib_kexp',
      name: 'KEXP Seattle',
      frequency: '90.3 FM',
      subtitle: 'Rock & Indie • English',
      imageUrl: 'assets/images/radio_logos/KEXP Seattle.webp',
      streamUrl: 'https://kexp-mp3-128.streamguys1.com/kexp128.mp3',
      category: 'Rock & Indie',
      rating: 4.9,
    ),
    RadioStationModel(
      id: 'lib_abc_news',
      name: 'ABC News',
      frequency: 'News & Talk',
      subtitle: 'News & Talk • English',
      imageUrl: 'assets/images/radio_logos/ABC News.webp',
      streamUrl: 'http://abc.streamguys1.com/live/newsradio/icecast.audio',
      category: 'News & Talk',
      rating: 4.2,
    ),
  ];

  List<RadioStationModel> get _libraryRadioStations {
    final favs = _radioFavorites.favorites;
    final cached = RadioApiService.cachedStations;
    final combined = <RadioStationModel>[];
    final seenIds = <String>{};
    for (final s in [...favs, ...cached, ..._fallbackLibraryStations]) {
      if (seenIds.add(s.id)) {
        combined.add(s);
      }
      if (combined.length >= 4 && favs.length <= 4) {
        if (favs.isNotEmpty && seenIds.length >= favs.length) break;
      }
    }
    return combined;
  }

  List<({IconData icon, String label, String route, String count})>
      get _quickCategories => [
            (
              icon: Icons.music_note_rounded,
              label: 'Songs',
              route: '/library-songs',
              count: '${_appState.likedSongsVaultCount}',
            ),
            (
              icon: Icons.album_rounded,
              label: 'Albums',
              route: '/library-albums',
              count: '9',
            ),
            (
              icon: Icons.mic_external_on_rounded,
              label: 'Artists',
              route: '/library-artists',
              count: '18',
            ),
            (
              icon: Icons.queue_music_rounded,
              label: 'Playlists',
              route: '/library-playlists',
              count: '${12 + _appState.customPlaylists.length}',
            ),
            (
              icon: Icons.podcasts_rounded,
              label: 'Podcasts',
              route: '/podcasts',
              count: '${_appState.savedPodcasts.length}',
            ),
            (
              icon: Icons.radio_rounded,
              label: 'Radio',
              route: '/radio',
              count: '${_libraryRadioStations.length}',
            ),
          ];

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onGlobalStateChanged);
    _radioFavorites.addListener(_onGlobalStateChanged);
    _radioAudio.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _radioFavorites.removeListener(_onGlobalStateChanged);
    _radioAudio.removeListener(_onGlobalStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  List<BoxShadow> get _softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 68,
                bottom: bottomPadding + 160,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSearchOpen) ...[
                      _buildSearchInput(),
                      const SizedBox(height: 14),
                    ],

                    // Apple Music style quick category list
                    _buildAppleMusicCategoryList(),
                    const SizedBox(height: 20),

                    // Podcasts saved in Library
                    _buildSavedPodcastsSection(),
                    const SizedBox(height: 20),

                    // Saved & live Radio stations in Library
                    _buildSavedRadioSection(),
                  ],
                ),
              ),
            ),
          ),

          // Sticky Spotify-style Top Header + Filter Chips
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildSpotifyStickyHeader(topPadding),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: _buildFloatingMiniPlayer(),
          ),

          // Fixed Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildSpotifyStickyHeader(double topPadding) {
    final p = DundaPalette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: p.glassSurface,
            border: Border(
              bottom: BorderSide(
                color: p.border.withValues(alpha: 0.7),
                width: 0.8,
              ),
            ),
            boxShadow: p.cardShadow,
          ),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  PressableScaleButton(
                    pressedScale: 0.94,
                    onTap: () => Navigator.of(context).pushNamed('/profile'),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: p.accent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'CM',
                        style: DundaTypography.labelSm(
                          color: DundaColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                  Expanded(
                    child: Text(
                      'My Library',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineLg(
                        color: p.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  _TopHeaderIconButton(
                    icon: _isSearchOpen
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    onTap: () {
                      setState(() {
                        _isSearchOpen = !_isSearchOpen;
                        if (!_isSearchOpen) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  _TopHeaderIconButton(
                    icon: Icons.add_rounded,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/library-playlists'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _softShadow,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        decoration: InputDecoration(
          hintText: 'Find in Your Library',
          hintStyle: DundaTypography.bodyMd(
            color: DundaColors.onSurfaceVariant,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: DundaColors.onSurfaceVariant,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 11,
          ),
        ),
      ),
    );
  }

  /// Apple Music style category list at the top of the Library
  Widget _buildAppleMusicCategoryList() {
    final p = DundaPalette.of(context);
    final q = _searchQuery.trim().toLowerCase();
    final categories = _quickCategories
        .where((c) => q.isEmpty || c.label.toLowerCase().contains(q))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border.withValues(alpha: 0.75)),
        boxShadow: p.cardShadow,
      ),
      child: Column(
        children: [
          for (int i = 0; i < categories.length; i++) ...[
            PressableScaleButton(
              pressedScale: 0.99,
              onTap: () => Navigator.of(context).pushNamed(categories[i].route),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: p.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        categories[i].icon,
                        size: 19,
                        color: p.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        categories[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: p.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      categories[i].count,
                      style: DundaTypography.bodySm(
                        color: p.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: p.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (i < categories.length - 1)
              Divider(
                height: 1,
                indent: 58,
                endIndent: 14,
                color: p.border.withValues(alpha: 0.8),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSavedPodcastsSection() {
    final p = DundaPalette.of(context);
    final q = _searchQuery.trim().toLowerCase();
    final items = _appState.savedPodcasts
        .where(
          (item) =>
              q.isEmpty ||
              item.title.toLowerCase().contains(q) ||
              item.hostOrShow.toLowerCase().contains(q) ||
              item.category.toLowerCase().contains(q),
        )
        .toList();

    return Column(
      key: const Key('library_podcasts_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'SAVED PODCASTS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: p.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).pushNamed('/podcasts'),
                child: Text(
                  'Browse',
                  style: DundaTypography.labelMd(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border.withValues(alpha: 0.75)),
            ),
            child: Text(
              'No saved podcasts match your search.',
              style: DundaTypography.bodySm(color: p.onSurfaceVariant),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border.withValues(alpha: 0.75)),
              boxShadow: p.cardShadow,
            ),
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  PressableScaleButton(
                    pressedScale: 0.99,
                    onTap: () {
                      final item = items[i];
                      if (item.isEpisode) {
                        Navigator.of(context).push(
                          DundaPodcastPlayerScreen.buildRoute(
                            showTitle: item.hostOrShow,
                            episodeTitle: item.title,
                            imageUrl: item.imageUrl,
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DundaPodcastShowScreen(
                              showTitle: item.title,
                              hostName: item.hostOrShow,
                              category: item.category,
                              imageUrl: item.imageUrl,
                            ),
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: p.accentSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: DundaNetworkImage(
                              url: items[i].imageUrl,
                              fit: BoxFit.cover,
                              errorWidget: Icon(
                                Icons.podcasts_rounded,
                                size: 22,
                                color: p.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  items[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: p.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${items[i].hostOrShow} • ${items[i].durationLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: p.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: () =>
                                _appState.toggleSavePodcast(items[i].id),
                            icon: Icon(
                              _appState.isPodcastSaved(items[i].id)
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_outline_rounded,
                              size: 20,
                              color: p.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < items.length - 1)
                    Divider(
                      height: 1,
                      indent: 70,
                      endIndent: 14,
                      color: p.border.withValues(alpha: 0.8),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSavedRadioSection() {
    final p = DundaPalette.of(context);
    final q = _searchQuery.trim().toLowerCase();
    final stations = _libraryRadioStations
        .where(
          (s) =>
              q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q) ||
              s.subtitle.toLowerCase().contains(q),
        )
        .toList();

    return Column(
      key: const Key('library_radio_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _radioFavorites.favorites.isNotEmpty
                      ? 'SAVED RADIO STATIONS'
                      : 'RADIO STATIONS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelMd(
                    color: p.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).pushNamed('/radio'),
                child: Text(
                  'Explore Radio',
                  style: DundaTypography.labelMd(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (stations.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border.withValues(alpha: 0.75)),
            ),
            child: Text(
              'No radio stations match your search.',
              style: DundaTypography.bodySm(color: p.onSurfaceVariant),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border.withValues(alpha: 0.75)),
              boxShadow: p.cardShadow,
            ),
            child: Column(
              children: [
                for (int i = 0; i < stations.length; i++) ...[
                  PressableScaleButton(
                    pressedScale: 0.99,
                    onTap: () {
                      final st = stations[i];
                      _radioAudio.play(st, stations);
                      Navigator.of(context).push(
                        DundaRadioStationScreen.buildRoute(
                          stationId: st.id,
                          stationName: st.name,
                          frequency: st.frequency,
                          showTitle: st.subtitle,
                          imageUrl: st.imageUrl,
                          streamUrl: st.streamUrl,
                          playlist: stations,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: p.accentSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: stations[i].imageUrl.startsWith('http')
                                ? DundaNetworkImage(
                                    url: stations[i].imageUrl,
                                    fit: BoxFit.cover,
                                    errorWidget: Icon(
                                      Icons.radio_rounded,
                                      size: 22,
                                      color: p.accent,
                                    ),
                                  )
                                : stations[i].imageUrl.isNotEmpty
                                    ? Image.asset(
                                        stations[i].imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.radio_rounded,
                                          size: 22,
                                          color: p.accent,
                                        ),
                                      )
                                    : Icon(
                                        Icons.radio_rounded,
                                        size: 22,
                                        color: p.accent,
                                      ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stations[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: p.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${stations[i].category} • ${stations[i].subtitle}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: p.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: () =>
                                _radioFavorites.toggle(stations[i]),
                            icon: Icon(
                              _radioFavorites.isFavorite(stations[i].id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              size: 20,
                              color: _radioFavorites.isFavorite(stations[i].id)
                                  ? p.accent
                                  : p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < stations.length - 1)
                    Divider(
                      height: 1,
                      indent: 70,
                      endIndent: 14,
                      color: p.border.withValues(alpha: 0.8),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFloatingMiniPlayer() {
    return const DundaMiniPlayer(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return DundaBottomNavBar(
      activeTab: 'library',
      bottomPadding: bottomPadding,
    );
  }
}

class _TopHeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopHeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    return PressableScaleButton(
      pressedScale: 0.92,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: 22,
          color: p.onSurface,
        ),
      ),
    );
  }
}
