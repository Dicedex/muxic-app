import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Dunda — Spotify & Apple Music inspired Library Screen
class DundaLibraryScreen extends StatefulWidget {
  const DundaLibraryScreen({super.key});

  @override
  State<DundaLibraryScreen> createState() => _DundaLibraryScreenState();
}

class _DundaLibraryScreenState extends State<DundaLibraryScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';

  bool get _isMiniPlayerPlaying => _appState.isPlaying;
  bool get _isMiniPlayerFavorited => _appState.isCurrentTrackLiked;

  static const List<({IconData icon, String label, String route, String count})>
      _appleQuickCategories = [
    (
      icon: Icons.music_note_rounded,
      label: 'Songs',
      route: '/library-songs',
      count: '142',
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
      count: '12',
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
          padding: EdgeInsets.only(top: topPadding),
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
                      decoration: const BoxDecoration(
                        color: DundaColors.secondary,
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
                    onTap: () => Navigator.of(context).pushNamed('/settings'),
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
    final q = _searchQuery.trim().toLowerCase();
    final categories = _appleQuickCategories
        .where((c) => q.isEmpty || c.label.toLowerCase().contains(q))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _softShadow,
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
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(
                      categories[i].icon,
                      size: 21,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        categories[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      categories[i].count,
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
            if (i < categories.length - 1)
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
    final color =
        isActive ? DundaColors.secondary : DundaColors.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? DundaColors.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Icon(
                icon,
                size: 22,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: DundaTypography.labelSm(
                color: color,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
