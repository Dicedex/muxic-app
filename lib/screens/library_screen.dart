import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

class _LibraryMediaItem {
  final String title;
  final String subtitle;
  final String type; // 'Playlist' | 'Album' | 'Artist'
  final String imageUrl;
  final Color accentColor;
  final bool isPinned;
  final bool isArtist;

  const _LibraryMediaItem({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.imageUrl,
    required this.accentColor,
    this.isPinned = false,
    this.isArtist = false,
  });
}

/// Dunda — Spotify & Apple Music inspired Library Screen
class DundaLibraryScreen extends StatefulWidget {
  const DundaLibraryScreen({super.key});

  @override
  State<DundaLibraryScreen> createState() => _DundaLibraryScreenState();
}

class _DundaLibraryScreenState extends State<DundaLibraryScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';
  bool _isGridView = false;
  bool _sortByAlphabetical = false;
  bool _isSearchOpen = false;
  String _searchQuery = '';

  bool get _isZeroDataActive => _appState.isZeroDataOfflineOnly;
  bool get _isMiniPlayerPlaying => _appState.isPlaying;
  bool get _isMiniPlayerFavorited => _appState.isCurrentTrackLiked;
  bool get _isAutoCacheEnabled => _appState.autoCacheOnWifi;

  static const List<String> _spotifyFilters = [
    'All',
    'Playlists',
    'Albums',
    'Artists',
    'Downloaded',
  ];

  static const List<({IconData icon, String label, String filter, String count})>
      _appleQuickCategories = [
    (
      icon: Icons.queue_music_rounded,
      label: 'Playlists',
      filter: 'Playlists',
      count: '12',
    ),
    (
      icon: Icons.mic_external_on_rounded,
      label: 'Artists',
      filter: 'Artists',
      count: '18',
    ),
    (
      icon: Icons.album_rounded,
      label: 'Albums',
      filter: 'Albums',
      count: '9',
    ),
    (
      icon: Icons.favorite_rounded,
      label: 'Liked Songs',
      filter: 'All',
      count: '142',
    ),
  ];

  static const List<String> _commuteCollageUrls = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCX3sKwFT_RJerV9s56tlrus8hApvGFaLuI2pSuuY8Q7G3MOLMHyqra71iDpvvQj22MPOkyDrjpsH6T1-DFUW2XFC_kafPIQBhNRWg8skMEtwgQobWw2jx2CJNz4bvd5QtLGPZRWoFpz015LEtnUCveR0TtZhwU43gKrEg30v-x6iqPwdpyrbcDWJd3iJTF6o8i7OHasOX0j1R29UCwyG0m-qfZAjYyPGg2EL-3IXw',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuC5RBL7aJG0WB1KlN2TdPnAvM4tVdHp8SJ3NqAlvSh5WEcsZtaTj4f6qIWmcNEq1qdaRiM7iJGFngY5EtCvWFaPacx7bQf2BCgStFd35xr4PfnIClzXVnvQgTV26NPz8ioMyJnhpai1NUGjqkGcdF3xSk6CQlb9gOvMwEg7De0NkPw8tCBxJYNMNjY2hw9agqnxuYQm6nG6kd853c1TheAjZrrXeDHSUFY0clML8N8',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBy_fJWNyiBLFrG9TawC9916ndAy43wj_18ymHtUjHs7wVnU6WitDsfdfkqdhCCp8kLA5c_RCSEWksbHS4ad9edfwSqNWwoF3ezjB385mj_QzfaiN1lgK8D3l2ifYRmUcbMzQqkk9d2xCYOmSwyIvInrGqiYe_AHD9eBDUwEna_qtfsK9wOJva5Phfdv8CM48_SEoKfekblMxEE_apwMy7bSoEAzuheA7v0Tryz8xc',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCZ8Zn6OoKPn46cbVQ6yszKi-0ZC7NRBbUp0B-nOqsTBu4xzEpI4QreNUukCLJFvDNceJG8Wirvex3HBL1fZgSrvhOV6dGkgiOJD7gvBBEMpu2z9RimfCueNFNaAGKalU_GA9GA7V24G-OnQ7JU3g7QOGo2Iw90h2EV-6qMYg9HhXKc7KuaCG7PZDbEf7_V4XZKUj2BWKGkDacvzNY8eiwaiIZaYPDUVC19Pejvppo',
  ];

  static const List<_LibraryMediaItem> _libraryItems = [
    _LibraryMediaItem(
      title: 'Global Hits 2025 Offline',
      subtitle: 'Playlist • Yo Maps, Macky 2, Chile One',
      type: 'Playlists',
      accentColor: Color(0xFF059669),
      isPinned: true,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBvoQOT9tZCL7zTWWsnCPmYtPtjRw4JuEpjVhxhX3J6OStScOB3Tkpswj3FrEIpN5VH4wWPL466jjNkUCwFzbd7_t9-Lh6bczpHsSK0VHOoFmahyXcSwUI653sdbYmr1wS5KYxdpiLBtSHY61HnbZBxRbZkbFSpRE1YRMyMlTFPWOm4cZUqbvjuHiXoS3YzKAv0VEmdFv-459dnovaxJEfhZ4fref0DUDneupS-TuU',
    ),
    _LibraryMediaItem(
      title: 'Drive Time Mix',
      subtitle: 'Playlist • Smooth Afrobeats & R&B',
      type: 'Playlists',
      accentColor: Color(0xFF3B28CC),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCYrC5zbehIhn8RSMXZAbnEMmZiUl44E-_DuQ-Goc9X3kMlVnjkb026u8QYdyAgcTVEHjXhRE6GfskSP_DmozhnBbdx5xiGNSQIlDUKXjIkAPBRgHXa7gzGiIMtAd2OPEP8erkI60K9zeMmilheZ495R56k9NN-EbDJwQklbJ0utzBeriE7pXayvLVsfLF7C0dyHtYepmce5-Y2RxAzpLm5MynvGkDPp7LfmB7Rmx0',
    ),
    _LibraryMediaItem(
      title: 'Amapiano Weekend Stash',
      subtitle: 'Album • Log Drum & Club Anthems',
      type: 'Albums',
      accentColor: Color(0xFFD97706),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAa_GmxGa-caVOJ0hKjETQFJgdcjHNPya4LrbsSm8vbr8xabrYRUKNLrq-6U3BdNSyBcrFClq-ZAxwuEG4C7TdPsDcu89LR95uVTXicReTksCcF6dCBJg9LFBOyyBXIJbYPvkpWl0S9tbTQbyRR3RKd-1oViJPsEULpr9ga4TQtYlnDwt26O72C7uFeKUEcSp6NkCm2N58SkPRfX1Kf52E1k1CO0A8OUgFzZ_l6S0U',
    ),
    _LibraryMediaItem(
      title: 'Sunday Soul & Gospel',
      subtitle: 'Album • Praise & Acoustic Sessions',
      type: 'Albums',
      accentColor: Color(0xFF0F766E),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC0y9MQCSR-W46A_wynoYHYY91JIoMfjqJJqWo-48N6Dwiilhvbl-a1Rnv761hC9lvqAfRc52p0v3lS11kiE3qvhUX83LS1UXaNag_lZ_268nyTjh0NfXKdENRriHG6qM6OD4XiwnhdOOctEfPyR4AEReyxIsWEaHXGlgT4vaL6Zl5o5I4IRtcTKY0FzYO6iiHPEWv_VaRHlAVbjNdS6HpfWn6QjZGfE7gYLt8llV8',
    ),
    _LibraryMediaItem(
      title: 'Yo Maps',
      subtitle: 'Artist • 14 Downloaded Tracks',
      type: 'Artists',
      accentColor: Color(0xFF121212),
      isArtist: true,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  List<_LibraryMediaItem> get _filteredItems {
    final list = _libraryItems.where((item) {
      final matchesFilter = _selectedFilter == 'All' ||
          _selectedFilter == 'Downloaded' ||
          item.type == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();

    if (_sortByAlphabetical) {
      list.sort((a, b) => a.title.compareTo(b.title));
    }
    return list;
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
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 108,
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

                    // Spotify style Sort & Grid/List View Toggle bar
                    _buildSpotifySortAndLayoutBar(),
                    const SizedBox(height: 12),

                    // Pinned & Recently Added Media (List or 2-Column Grid)
                    if (_isGridView)
                      _buildAppleMusicGridSection()
                    else
                      _buildSpotifyListSection(),

                    const SizedBox(height: 22),

                    // Offline & Downloads Settings Strip
                    _buildOfflineSettingsCard(),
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
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding, bottom: 10),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.92),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Title Row (Avatar + Library Title + Search + Add)
              SizedBox(
                height: 54,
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
                          decoration: const BoxDecoration(
                            color: DundaColors.onSurface,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'CM',
                            style: DundaTypography.labelSm(
                              color: DundaColors.surfaceContainerLowest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Saved Music',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineLg(
                            color: DundaColors.onSurface,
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
                            Navigator.of(context).pushNamed('/settings'),
                      ),
                    ],
                  ),
                ),
              ),

              // Spotify Filter Pills Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (int i = 0; i < _spotifyFilters.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      PressableScaleButton(
                        pressedScale: 0.96,
                        onTap: () => setState(
                          () => _selectedFilter = _spotifyFilters[i],
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedFilter == _spotifyFilters[i]
                                ? DundaColors.onSurface
                                : DundaColors.surfaceDim,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            _spotifyFilters[i],
                            style: DundaTypography.labelMd(
                              color: _selectedFilter == _spotifyFilters[i]
                                  ? DundaColors.surfaceContainerLowest
                                  : DundaColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _softShadow,
      ),
      child: Column(
        children: [
          for (int i = 0; i < _appleQuickCategories.length; i++) ...[
            PressableScaleButton(
              pressedScale: 0.99,
              onTap: () {
                setState(
                  () => _selectedFilter = _appleQuickCategories[i].filter,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(
                      _appleQuickCategories[i].icon,
                      size: 21,
                      color: DundaColors.onSurface,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _appleQuickCategories[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _appleQuickCategories[i].count,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (i < _appleQuickCategories.length - 1)
              Divider(
                height: 1,
                indent: 46,
                endIndent: 14,
                color: DundaColors.surfaceDim.withValues(alpha: 0.8),
              ),
          ],
        ],
      ),
    );
  }

  /// Spotify style Sort & Grid/List switcher row
  Widget _buildSpotifySortAndLayoutBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PressableScaleButton(
          pressedScale: 0.96,
          onTap: () =>
              setState(() => _sortByAlphabetical = !_sortByAlphabetical),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.swap_vert_rounded,
                size: 18,
                color: DundaColors.onSurface,
              ),
              const SizedBox(width: 4),
              Text(
                _sortByAlphabetical ? 'Alphabetical' : 'Recently Added',
                style: DundaTypography.labelMd(
                  color: DundaColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        PressableScaleButton(
          pressedScale: 0.92,
          onTap: () => setState(() => _isGridView = !_isGridView),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              _isGridView
                  ? Icons.format_list_bulleted_rounded
                  : Icons.grid_view_rounded,
              size: 20,
              color: DundaColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  /// Spotify style vertical list with Pinned items at the top
  Widget _buildSpotifyListSection() {
    final items = _filteredItems;
    return Column(
      children: [
        // 1. Pinned: Liked Songs (Spotify gradient heart tile)
        _buildSpotifyPinnedLikedRow(),
        const SizedBox(height: 10),

        // 2. Pinned: Auto-Commute Mix (2x2 collage tile)
        _buildSpotifyPinnedCommuteRow(),

        // 3. Collection items
        for (int i = 0; i < items.length; i++) ...[
          const SizedBox(height: 10),
          _buildSpotifyMediaRow(items[i]),
        ],
      ],
    );
  }

  Widget _buildSpotifyPinnedLikedRow() {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => Navigator.of(context).pushNamed('/player'),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4338CA),
                    Color(0xFF7C3AED),
                    Color(0xFFA855F7),
                  ],
                ),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Liked Songs',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.push_pin_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.download_done_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Playlist • ${_appState.likedSongsVaultCount} songs',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpotifyPinnedCommuteRow() {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => Navigator.of(context).pushNamed('/player'),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _softShadow,
        ),
        child: Row(
          children: [
            _buildCollageSquare(56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Auto-Commute Mix',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.push_pin_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Playlist • Updated daily • 18 songs',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpotifyMediaRow(_LibraryMediaItem item) {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => Navigator.of(context).pushNamed(
        item.isArtist ? '/artist' : '/player',
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _softShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(item.isArtist ? 9999 : 10),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: item.accentColor.withValues(alpha: 0.15),
                    child: Icon(
                      item.isArtist
                          ? Icons.person_rounded
                          : Icons.music_note_rounded,
                      color: item.accentColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (item.isPinned) ...[
                        const Icon(
                          Icons.push_pin_rounded,
                          size: 13,
                          color: Color(0xFF059669),
                        ),
                        const SizedBox(width: 4),
                      ],
                      const Icon(
                        Icons.download_done_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Apple Music style 2-column Recently Added cover grid
  Widget _buildAppleMusicGridSection() {
    final items = _filteredItems;
    return LayoutBuilder(
      builder: (context, constraints) {
        const double spacing = 12;
        final double cardWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: 14,
          children: [
            // 1. Liked Songs Grid Tile
            SizedBox(
              width: cardWidth,
              child: PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => Navigator.of(context).pushNamed('/player'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: cardWidth,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF4338CA),
                            Color(0xFF7C3AED),
                            Color(0xFFA855F7),
                          ],
                        ),
                        boxShadow: _softShadow,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Liked Songs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_appState.likedSongsVaultCount} songs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Auto-Commute Mix Grid Tile
            SizedBox(
              width: cardWidth,
              child: PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => Navigator.of(context).pushNamed('/player'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCollageSquare(cardWidth),
                    const SizedBox(height: 8),
                    Text(
                      'Auto-Commute Mix',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Updated daily',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Remaining Items
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: PressableScaleButton(
                  pressedScale: 0.97,
                  onTap: () => Navigator.of(context).pushNamed(
                    item.isArtist ? '/artist' : '/player',
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: cardWidth,
                          height: cardWidth,
                          child: Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: item.accentColor.withValues(alpha: 0.15),
                              child: Icon(
                                Icons.music_note_rounded,
                                color: item.accentColor,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCollageSquare(double size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: size,
        height: size,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 4,
          itemBuilder: (_, index) => Image.network(
            _commuteCollageUrls[index],
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: DundaColors.surfaceDim,
            ),
          ),
        ),
      ),
    );
  }

  /// Compact Offline & Downloads Preferences Card
  Widget _buildOfflineSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _softShadow,
      ),
      child: Column(
        children: [
          // Row 1: Downloaded Only (Zero-Data)
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceDim,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.download_for_offline_rounded,
                  size: 19,
                  color: DundaColors.onSurface,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Downloaded Only',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.onSurface,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            'ZERO-DATA',
                            style: DundaTypography.labelSm(
                              color: DundaColors.surfaceContainerLowest,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 8.5),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '7-Day Offline Pass',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _isZeroDataActive,
                activeTrackColor: DundaColors.onSurface,
                activeThumbColor: DundaColors.primary,
                onChanged: (_) => _appState.toggleZeroDataOfflineOnly(),
              ),
            ],
          ),
          Divider(
            height: 18,
            color: DundaColors.surfaceDim.withValues(alpha: 0.8),
          ),
          // Row 2: Auto-Save on Wi-Fi
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceDim,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.wifi_rounded,
                  size: 19,
                  color: DundaColors.onSurface,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Auto-Save on Wi-Fi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.titleSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Download liked songs automatically over Wi-Fi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _isAutoCacheEnabled,
                activeTrackColor: DundaColors.onSurface,
                activeThumbColor: DundaColors.primary,
                onChanged: (_) => _appState.toggleAutoCacheOnWifi(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingMiniPlayer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: PressableScaleButton(
        pressedScale: 0.985,
        onTap: () => Navigator.of(context).pushNamed('/player'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Image.network(
                    _appState.currentTrack.artworkUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: DundaColors.surfaceDim,
                      child: const Icon(
                        Icons.music_note_rounded,
                        color: DundaColors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _appState.currentTrack.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _appState.currentTrack.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _appState.toggleLikeCurrentTrack,
                icon: Icon(
                  _isMiniPlayerFavorited
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isMiniPlayerFavorited
                      ? DundaColors.secondary
                      : DundaColors.onSurfaceVariant,
                  size: 20,
                ),
                visualDensity: VisualDensity.compact,
              ),
              PressableScaleButton(
                pressedScale: 0.92,
                onTap: _appState.togglePlayPause,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: DundaColors.onSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isMiniPlayerPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: DundaColors.primary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.92),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _LibraryBottomNavTab(
                  icon: Icons.radio_outlined,
                  label: 'Home',
                  isActive: false,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/home'),
                ),
                _LibraryBottomNavTab(
                  icon: Icons.travel_explore_rounded,
                  label: 'Explore',
                  isActive: false,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/explore'),
                ),
                _LibraryBottomNavTab(
                  icon: Icons.waves_rounded,
                  label: 'Library',
                  isActive: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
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
    return PressableScaleButton(
      pressedScale: 0.92,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: 22,
          color: DundaColors.onSurface,
        ),
      ),
    );
  }
}

class _LibraryBottomNavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _LibraryBottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive
                  ? DundaColors.onSurface
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: DundaTypography.labelSm(
                color: isActive
                    ? DundaColors.onSurface
                    : DundaColors.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
