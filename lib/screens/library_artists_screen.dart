import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_mini_player.dart';

class _SavedArtistData {
  final String name;
  final String genre;
  final String stats;
  final String imageUrl;

  const _SavedArtistData({
    required this.name,
    required this.genre,
    required this.stats,
    required this.imageUrl,
  });
}

/// Library Sub-Screen: Artists
class DundaLibraryArtistsScreen extends StatefulWidget {
  const DundaLibraryArtistsScreen({super.key});

  @override
  State<DundaLibraryArtistsScreen> createState() =>
      _DundaLibraryArtistsScreenState();
}

class _DundaLibraryArtistsScreenState extends State<DundaLibraryArtistsScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _followedNames = {
    'Yo Maps',
    'Chef 187',
    'Macky 2',
    'Towela Kaira',
  };

  bool _isSearchOpen = false;
  String _searchQuery = '';

  static const List<_SavedArtistData> _artists = [
    _SavedArtistData(
      name: 'Yo Maps',
      genre: 'Afro-Pop • Kalindula',
      stats: '14 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
    ),
    _SavedArtistData(
      name: 'Chef 187',
      genre: 'Hip-Hop • Copperbelt Rap',
      stats: '9 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
    ),
    _SavedArtistData(
      name: 'Dizmo',
      genre: 'Street Hip-Hop • Drill',
      stats: '7 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
    ),
    _SavedArtistData(
      name: 'Towela Kaira',
      genre: 'Afro-Soul • R&B',
      stats: '6 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAyuYOavrAo2i6k2apxkCgceguCBNYdXfC8FODEmuZ9aBTun8uqua7OrYqxeUb99UPC9imYIstt2JGftP4WpONLFejw-79ThoK_buNY4mb4y8vhvDZZw0SXK-u32_jGKS7bTpqcZLWGiUI_b0liJT1AmKhGmGximygGjwtDvHUBpOZQ0_k8Y7KkLluxtJnZFWTNYc2fz9Gc3E17M2qXBTRCs-3gdeldeibCAI0QY_k',
    ),
    _SavedArtistData(
      name: 'Macky 2',
      genre: 'Hip-Hop Legend',
      stats: '11 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB_jqAMpWj5NsbEFCTdBfxuVINpGJEe_oHqkTVn04SUVDtNm74l4EnIgjCyOzg1PVYz3XsVKz6Z8uDLbbeNYpzJoJwyv92-m7WY3hFe1n9N6bLApJfPGdl_2jbp3EPqouHuV7rErobanHdJ6GEUMYhBNY7QvTRup8LCjohc1mH_WVK2kNOeS55G2pUlojy3MK4Q-bIMSDPLX_1fDOx7LDdvx5oA59g2y3gXMN4bSh8',
    ),
    _SavedArtistData(
      name: 'Cleo Ice Queen',
      genre: 'Hip-Hop • Afrobeats',
      stats: '5 saved tracks',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB9qxK0XV0EPLND5cpkaKkGydmi6tbmBYp4LEc1IvqVqO33XXPZibe80rB4cMl9f2VPTTpdtO3OV8CTGHZEA8BvDUoMwNUmPUjKoEy6j7f5hZlYipYjdvJ9-Lpta3o0bx-Wru6b64xP97FYMCkkvNY53zEJhk_IT8VRg1knCQKJfu-tte0Z9uFqI59TvLL_sh60I9PiuTAaDnh5_6Z9toKijzkM5rZ-h-5901KWVNM',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  List<_SavedArtistData> get _filteredArtists {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _artists;
    return _artists
        .where((a) =>
            a.name.toLowerCase().contains(q) ||
            a.genre.toLowerCase().contains(q))
        .toList();
  }

  List<BoxShadow> get _cardShadow => [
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
    final artists = _filteredArtists;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 70,
                bottom: bottomPadding + 110,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSearchOpen) ...[
                      _buildSearchField(),
                      const SizedBox(height: 14),
                    ],
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 16,
                          decoration: BoxDecoration(
                            color: DundaColors.secondary,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${artists.length} artists in your library',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildArtistGrid(artists),
                  ],
                ),
              ),
            ),
          ),

          // Centered Sticky Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPadding),
          ),

          // Floating Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 10,
            child: _buildMiniPlayer(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.92),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Text(
                      'Artists',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineLg(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: DundaColors.onSurface,
                            size: 24,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          setState(() {
                            _isSearchOpen = !_isSearchOpen;
                            if (!_isSearchOpen) {
                              _searchController.clear();
                              _searchQuery = '';
                            }
                          });
                        },
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            _isSearchOpen
                                ? Icons.close_rounded
                                : Icons.search_rounded,
                            color: DundaColors.secondary,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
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
        boxShadow: _cardShadow,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        decoration: InputDecoration(
          hintText: 'Search artists...',
          hintStyle: DundaTypography.bodyMd(
            color: DundaColors.onSurfaceVariant,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: DundaColors.secondary,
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

  Widget _buildArtistGrid(List<_SavedArtistData> artists) {
    if (artists.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _cardShadow,
        ),
        child: Center(
          child: Text(
            'No artists match your search.',
            style: DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth >= 600 ? 3 : 2;
        const double spacing = 12;
        final double cardWidth =
            (constraints.maxWidth - (cols - 1) * spacing) / cols;
        final double avatarSize = (cardWidth * 0.56).clamp(68.0, 108.0);

        return Wrap(
          spacing: spacing,
          runSpacing: 14,
          children: [
            for (final artist in artists)
              SizedBox(
                width: cardWidth,
                child: _buildArtistGridCard(artist, avatarSize),
              ),
          ],
        );
      },
    );
  }

  Widget _buildArtistGridCard(_SavedArtistData artist, double avatarSize) {
    final isFollowing = _followedNames.contains(artist.name);

    return PressableScaleButton(
      pressedScale: 0.97,
      onTap: () => Navigator.of(context).pushNamed('/artist'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: DundaColors.surfaceDim.withValues(alpha: 0.7),
          ),
          boxShadow: _cardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isFollowing
                          ? DundaColors.secondary
                          : DundaColors.surfaceDim,
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      artist.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: DundaColors.primaryContainer,
                        child: const Icon(
                          Icons.person_rounded,
                          color: DundaColors.secondary,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: DundaColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              artist.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              artist.genre,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontSize: 11.5),
            ),
            const SizedBox(height: 2),
            Text(
              artist.stats,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.labelSm(
                color: DundaColors.secondary,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 10),
            ),
            const SizedBox(height: 10),
            PressableScaleButton(
              pressedScale: 0.94,
              onTap: () {
                setState(() {
                  if (isFollowing) {
                    _followedNames.remove(artist.name);
                  } else {
                    _followedNames.add(artist.name);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isFollowing
                      ? DundaColors.primaryContainer
                      : DundaColors.secondary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isFollowing ? Icons.check_rounded : Icons.add_rounded,
                      size: 13,
                      color: isFollowing
                          ? DundaColors.secondary
                          : DundaColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isFollowing ? 'Following' : 'Follow',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: isFollowing
                              ? DundaColors.secondary
                              : DundaColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    return const DundaMiniPlayer(
      padding: EdgeInsets.symmetric(horizontal: 12),
    );
  }
}
