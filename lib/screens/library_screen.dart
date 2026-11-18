import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

class _PlaylistCollectionItem {
  final String title;
  final String subtitle;
  final String sizeLabel;
  final String category;
  final String imageUrl;
  final Color accentColor;

  const _PlaylistCollectionItem({
    required this.title,
    required this.subtitle,
    required this.sizeLabel,
    required this.category,
    required this.imageUrl,
    required this.accentColor,
  });
}

/// Dunda — Redesigned Library (Offline Vault) Screen
class DundaLibraryScreen extends StatefulWidget {
  const DundaLibraryScreen({super.key});

  @override
  State<DundaLibraryScreen> createState() => _DundaLibraryScreenState();
}

class _DundaLibraryScreenState extends State<DundaLibraryScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';
  bool _isSearchVisible = false;
  String _searchQuery = '';

  bool get _isZeroDataActive => _appState.isZeroDataOfflineOnly;
  bool get _isMiniPlayerPlaying => _appState.isPlaying;
  bool get _isMiniPlayerFavorited => _appState.isCurrentTrackLiked;
  bool get _isAutoCacheEnabled => _appState.autoCacheOnWifi;

  static const String _brandLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const List<String> _filters = [
    'All',
    'Playlists',
    'Downloads',
    'Liked Songs',
    'Albums',
  ];

  static const List<String> _commuteCollageUrls = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCX3sKwFT_RJerV9s56tlrus8hApvGFaLuI2pSuuY8Q7G3MOLMHyqra71iDpvvQj22MPOkyDrjpsH6T1-DFUW2XFC_kafPIQBhNRWg8skMEtwgQobWw2jx2CJNz4bvd5QtLGPZRWoFpz015LEtnUCveR0TtZhwU43gKrEg30v-x6iqPwdpyrbcDWJd3iJTF6o8i7OHasOX0j1R29UCwyG0m-qfZAjYyPGg2EL-3IXw',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuC5RBL7aJG0WB1KlN2TdPnAvM4tVdHp8SJ3NqAlvSh5WEcsZtaTj4f6qIWmcNEq1qdaRiM7iJGFngY5EtCvWFaPacx7bQf2BCgStFd35xr4PfnIClzXVnvQgTV26NPz8ioMyJnhpai1NUGjqkGcdF3xSk6CQlb9gOvMwEg7De0NkPw8tCBxJYNMNjY2hw9agqnxuYQm6nG6kd853c1TheAjZrrXeDHSUFY0clML8N8',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBy_fJWNyiBLFrG9TawC9916ndAy43wj_18ymHtUjHs7wVnU6WitDsfdfkqdhCCp8kLA5c_RCSEWksbHS4ad9edfwSqNWwoF3ezjB385mj_QzfaiN1lgK8D3l2ifYRmUcbMzQqkk9d2xCYOmSwyIvInrGqiYe_AHD9eBDUwEna_qtfsK9wOJva5Phfdv8CM48_SEoKfekblMxEE_apwMy7bSoEAzuheA7v0Tryz8xc',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCZ8Zn6OoKPn46cbVQ6yszKi-0ZC7NRBbUp0B-nOqsTBu4xzEpI4QreNUukCLJFvDNceJG8Wirvex3HBL1fZgSrvhOV6dGkgiOJD7gvBBEMpu2z9RimfCueNFNaAGKalU_GA9GA7V24G-OnQ7JU3g7QOGo2Iw90h2EV-6qMYg9HhXKc7KuaCG7PZDbEf7_V4XZKUj2BWKGkDacvzNY8eiwaiIZaYPDUVC19Pejvppo',
  ];

  static const List<_PlaylistCollectionItem> _collections = [
    _PlaylistCollectionItem(
      title: 'Global Hits 2025 Offline',
      subtitle: '24 tracks • Yo Maps, Macky 2, Chile One',
      sizeLabel: '68 MB',
      category: 'Playlists',
      accentColor: Color(0xFF059669),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBvoQOT9tZCL7zTWWsnCPmYtPtjRw4JuEpjVhxhX3J6OStScOB3Tkpswj3FrEIpN5VH4wWPL466jjNkUCwFzbd7_t9-Lh6bczpHsSK0VHOoFmahyXcSwUI653sdbYmr1wS5KYxdpiLBtSHY61HnbZBxRbZkbFSpRE1YRMyMlTFPWOm4cZUqbvjuHiXoS3YzKAv0VEmdFv-459dnovaxJEfhZ4fref0DUDneupS-TuU',
    ),
    _PlaylistCollectionItem(
      title: 'Drive Time Mix',
      subtitle: '16 tracks • Smooth Afrobeats & R&B',
      sizeLabel: '44 MB',
      category: 'Playlists',
      accentColor: Color(0xFF3B28CC),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCYrC5zbehIhn8RSMXZAbnEMmZiUl44E-_DuQ-Goc9X3kMlVnjkb026u8QYdyAgcTVEHjXhRE6GfskSP_DmozhnBbdx5xiGNSQIlDUKXjIkAPBRgHXa7gzGiIMtAd2OPEP8erkI60K9zeMmilheZ495R56k9NN-EbDJwQklbJ0utzBeriE7pXayvLVsfLF7C0dyHtYepmce5-Y2RxAzpLm5MynvGkDPp7LfmB7Rmx0',
    ),
    _PlaylistCollectionItem(
      title: 'Amapiano Weekend Stash',
      subtitle: '22 tracks • Log Drum & Club Anthems',
      sizeLabel: '61 MB',
      category: 'Albums',
      accentColor: Color(0xFFD97706),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAa_GmxGa-caVOJ0hKjETQFJgdcjHNPya4LrbsSm8vbr8xabrYRUKNLrq-6U3BdNSyBcrFClq-ZAxwuEG4C7TdPsDcu89LR95uVTXicReTksCcF6dCBJg9LFBOyyBXIJbYPvkpWl0S9tbTQbyRR3RKd-1oViJPsEULpr9ga4TQtYlnDwt26O72C7uFeKUEcSp6NkCm2N58SkPRfX1Kf52E1k1CO0A8OUgFzZ_l6S0U',
    ),
    _PlaylistCollectionItem(
      title: 'Sunday Soul & Gospel',
      subtitle: '14 tracks • Praise & Acoustic Sessions',
      sizeLabel: '39 MB',
      category: 'Albums',
      accentColor: Color(0xFF0F766E),
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC0y9MQCSR-W46A_wynoYHYY91JIoMfjqJJqWo-48N6Dwiilhvbl-a1Rnv761hC9lvqAfRc52p0v3lS11kiE3qvhUX83LS1UXaNag_lZ_268nyTjh0NfXKdENRriHG6qM6OD4XiwnhdOOctEfPyR4AEReyxIsWEaHXGlgT4vaL6Zl5o5I4IRtcTKY0FzYO6iiHPEWv_VaRHlAVbjNdS6HpfWn6QjZGfE7gYLt8llV8',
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

  List<_PlaylistCollectionItem> get _filteredCollections {
    return _collections.where((item) {
      final matchesFilter = _selectedFilter == 'All' ||
          _selectedFilter == 'Downloads' ||
          item.category == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  List<BoxShadow> get _cardElevation => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final showPinnedCards = _selectedFilter == 'All' ||
        _selectedFilter == 'Liked Songs' ||
        _selectedFilter == 'Downloads' ||
        _selectedFilter == 'Playlists';

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 72,
                bottom: bottomPadding + 160,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSearchVisible) ...[
                      _buildSearchField(),
                      const SizedBox(height: 14),
                    ],
                    _buildVaultOverviewCard(),
                    const SizedBox(height: 16),
                    _buildFilterStrip(),
                    const SizedBox(height: 18),
                    if (showPinnedCards) ...[
                      _buildQuickAccessGrid(),
                      const SizedBox(height: 22),
                    ],
                    _buildCollectionsSection(),
                    const SizedBox(height: 18),
                    _buildAutoSaveCard(),
                  ],
                ),
              ),
            ),
          ),

          // Fixed Top Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedHeader(topPadding),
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

  Widget _buildFixedHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.90),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Image.network(
                      _brandLogoUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          color: DundaColors.onSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.library_music_rounded,
                          color: DundaColors.primary,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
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
                  _HeaderActionIcon(
                    icon: _isSearchVisible
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    onTap: () {
                      setState(() {
                        _isSearchVisible = !_isSearchVisible;
                        if (!_isSearchVisible) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  _HeaderActionIcon(
                    icon: Icons.tune_rounded,
                    onTap: () => Navigator.of(context).pushNamed('/settings'),
                  ),
                  const SizedBox(width: 6),
                  PressableScaleButton(
                    pressedScale: 0.94,
                    onTap: () => Navigator.of(context).pushNamed('/profile'),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: DundaColors.onSurface,
                        shape: BoxShape.circle,
                        boxShadow: _cardElevation,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _cardElevation,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        decoration: InputDecoration(
          hintText: 'Filter saved playlists & albums...',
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
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildVaultOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _cardElevation,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Offline Mode status + Zero-Data switch
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _isZeroDataActive
                                ? DundaColors.onSurface
                                : DundaColors.surfaceDim,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isZeroDataActive
                                    ? Icons.offline_pin_rounded
                                    : Icons.wifi_tethering_rounded,
                                size: 12,
                                color: _isZeroDataActive
                                    ? DundaColors.primary
                                    : DundaColors.onSurface,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'ZERO-DATA',
                                style: DundaTypography.labelSm(
                                  color: _isZeroDataActive
                                      ? DundaColors.surfaceContainerLowest
                                      : DundaColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Downloaded Only',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _isZeroDataActive
                          ? 'Mobile data paused • Playing local vault'
                          : '48 offline tracks • 1.4 GB cached',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _appState.toggleZeroDataOfflineOnly,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 30,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: _isZeroDataActive
                        ? DundaColors.onSurface
                        : DundaColors.surfaceDim,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: _isZeroDataActive
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _isZeroDataActive
                            ? DundaColors.primary
                            : DundaColors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Storage bar
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: const LinearProgressIndicator(
              value: 0.35,
              minHeight: 6,
              backgroundColor: DundaColors.surfaceDim,
              valueColor: AlwaysStoppedAnimation<Color>(
                DundaColors.onSurface,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 7-Day Offline Pass strip
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '7-Day Offline Pass',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• 5d left',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () =>
                    Navigator.of(context).pushReplacementNamed('/profile'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceDim,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'Extend',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterStrip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (int i = 0; i < _filters.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            PressableScaleButton(
              pressedScale: 0.96,
              onTap: () => setState(() => _selectedFilter = _filters[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _selectedFilter == _filters[i]
                      ? DundaColors.onSurface
                      : DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: _cardElevation,
                ),
                child: Text(
                  _filters[i],
                  style: DundaTypography.labelMd(
                    color: _selectedFilter == _filters[i]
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
    );
  }

  Widget _buildQuickAccessGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pinned Vault',
          style: DundaTypography.headlineMd(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // 1. Liked Songs Card
            Expanded(
              child: PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => Navigator.of(context).pushNamed('/player'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _cardElevation,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: DundaColors.onSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: DundaColors.primary,
                              size: 20,
                            ),
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: DundaColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: DundaColors.onPrimary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Liked Songs',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_appState.likedSongsVaultCount} tracks • Ready',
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
            ),
            const SizedBox(width: 12),

            // 2. Auto-Commute Mix Card
            Expanded(
              child: PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => Navigator.of(context).pushNamed('/player'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _cardElevation,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMiniCollageThumb(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceDim,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              'SMART',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: 9),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Auto-Commute Mix',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '18 tracks • Synced',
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
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniCollageThumb() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 40,
        height: 40,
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

  Widget _buildCollectionsSection() {
    final items = _filteredCollections;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Offline Playlists',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${items.length} collections',
              maxLines: 1,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              boxShadow: _cardElevation,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.library_music_outlined,
                  size: 28,
                  color: DundaColors.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'No matching saved collections',
                  style: DundaTypography.titleSm(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _buildCollectionTile(items[i]),
          ],
      ],
    );
  }

  Widget _buildCollectionTile(_PlaylistCollectionItem item) {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => Navigator.of(context).pushNamed('/player'),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _cardElevation,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: item.accentColor.withValues(alpha: 0.15),
                    child: Icon(
                      Icons.music_note_rounded,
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
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.download_done_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Offline • ${item.sizeLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: DundaColors.surfaceDim,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: DundaColors.onSurface,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoSaveCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardElevation,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: DundaColors.surfaceDim,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.wifi_rounded,
              color: DundaColors.onSurface,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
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
                  'Sync liked songs automatically without mobile data',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: _isAutoCacheEnabled,
            activeTrackColor: DundaColors.onSurface,
            activeThumbColor: DundaColors.primary,
            onChanged: (_) => _appState.toggleAutoCacheOnWifi(),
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
            borderRadius: BorderRadius.circular(16),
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
                borderRadius: BorderRadius.circular(10),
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

class _HeaderActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderActionIcon({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScaleButton(
      pressedScale: 0.92,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: DundaColors.surfaceDim.withValues(alpha: 0.7),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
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
