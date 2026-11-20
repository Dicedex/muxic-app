import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import 'playlist_detail_screen.dart';

/// Library Sub-Screen: Playlists
class DundaLibraryPlaylistsScreen extends StatefulWidget {
  const DundaLibraryPlaylistsScreen({super.key});

  @override
  State<DundaLibraryPlaylistsScreen> createState() =>
      _DundaLibraryPlaylistsScreenState();
}

class _DundaLibraryPlaylistsScreenState
    extends State<DundaLibraryPlaylistsScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';

  final List<DundaPlaylistData> _playlists = List<DundaPlaylistData>.of(
    DundaPlaylistData.catalog,
  );

  void _openPlaylist(DundaPlaylistData playlist) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DundaPlaylistDetailScreen(playlist: playlist),
      ),
    );
  }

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

  List<DundaPlaylistData> get _filteredPlaylists {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _playlists;
    return _playlists
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.subtitle.toLowerCase().contains(q) ||
            p.creatorName.toLowerCase().contains(q))
        .toList();
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  void _openCreatePlaylistSheet() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New Playlist',
                textAlign: TextAlign.center,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                autofocus: true,
                style: DundaTypography.bodyMd(color: DundaColors.onSurface),
                decoration: InputDecoration(
                  hintText: 'Playlist name...',
                  hintStyle: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: DundaColors.surfaceDim,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              PressableScaleButton(
                pressedScale: 0.97,
                onTap: () {
                  final name = controller.text.trim();
                  if (name.isNotEmpty) {
                    setState(() {
                      _playlists.insert(
                        0,
                        DundaPlaylistData(
                          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                          title: name,
                          subtitle: 'Created just now',
                          description:
                              'Custom personal playlist created in your Dunda offline library.',
                          creatorName: 'Chileshe Mwewa',
                          creatorHandle: '@chileshe_beats',
                          curatorRole: 'Created by You',
                          createdDate: 'Just now',
                          updatedLabel: 'Updated just now',
                          totalDuration: '0 min',
                          moodTags: 'Custom • Personal Mix',
                          visibility: 'Private • Offline Ready',
                          sizeLabel: '0 MB',
                          imageUrl: _appState.currentTrack.artworkUrl,
                          tracks: const [],
                        ),
                      );
                    });
                  }
                  Navigator.of(sheetCtx).pop();
                },
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: DundaColors.secondary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Create Playlist',
                    style: DundaTypography.titleSm(
                      color: DundaColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final playlists = _filteredPlaylists;

    return Scaffold(
      backgroundColor: DundaColors.surface,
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

                    // Create New Playlist Quick Card
                    PressableScaleButton(
                      pressedScale: 0.985,
                      onTap: _openCreatePlaylistSheet,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _cardShadow,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: DundaColors.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: DundaColors.secondary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'New Playlist',
                                    style: DundaTypography.titleSm(
                                      color: DundaColors.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Curate tracks for offline listening',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.bodySm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      '${playlists.length} playlists',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),

                    for (int i = 0; i < playlists.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _buildPlaylistRow(playlists[i]),
                    ],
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
                      'Playlists',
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                              width: 38,
                              height: 38,
                              child: Icon(
                                _isSearchOpen
                                    ? Icons.close_rounded
                                    : Icons.search_rounded,
                                color: DundaColors.secondary,
                                size: 22,
                              ),
                            ),
                          ),
                          PressableScaleButton(
                            pressedScale: 0.92,
                            onTap: _openCreatePlaylistSheet,
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.add_rounded,
                                color: DundaColors.secondary,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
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
          hintText: 'Search playlists...',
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

  Widget _buildPlaylistRow(DundaPlaylistData playlist) {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => _openPlaylist(playlist),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _cardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.network(
                  playlist.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: DundaColors.primaryContainer,
                    child: const Icon(
                      Icons.queue_music_rounded,
                      color: DundaColors.secondary,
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
                    playlist.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'By ${playlist.creatorName} • ${playlist.trackCount} tracks',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.download_done_rounded,
                        size: 13,
                        color: DundaColors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Offline • ${playlist.sizeLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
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
                color: DundaColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: DundaColors.secondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                  width: 40,
                  height: 40,
                  child: Image.network(
                    _appState.currentTrack.artworkUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: DundaColors.primaryContainer,
                      child: const Icon(
                        Icons.music_note_rounded,
                        color: DundaColors.secondary,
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
              PressableScaleButton(
                pressedScale: 0.92,
                onTap: _appState.togglePlayPause,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: DundaColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _appState.isPlaying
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
}
