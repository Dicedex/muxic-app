import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/library_toggle_button.dart';
import 'album_detail_screen.dart';

/// Library Sub-Screen: Albums
class DundaLibraryAlbumsScreen extends StatefulWidget {
  const DundaLibraryAlbumsScreen({super.key});

  @override
  State<DundaLibraryAlbumsScreen> createState() =>
      _DundaLibraryAlbumsScreenState();
}

class _DundaLibraryAlbumsScreenState extends State<DundaLibraryAlbumsScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  bool _isGridView = true;
  String _searchQuery = '';

  static const List<DundaAlbumData> _albums = DundaAlbumData.catalog;

  void _openAlbum(DundaAlbumData album) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DundaAlbumDetailScreen(album: album),
      ),
    );
  }

  void _playAlbum(DundaAlbumData album) {
    _appState.playRelease(
      releaseTitle: album.title,
      trackTitles: album.tracks.map((t) => t.title).toList(),
    );
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Playing "${album.title}" (${album.trackCount} ${album.isSingle ? 'track' : 'tracks'})',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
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

  List<DundaAlbumData> get _filteredAlbums {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _albums;
    return _albums
        .where((a) =>
            a.title.toLowerCase().contains(q) ||
            a.artist.toLowerCase().contains(q))
        .toList();
  }

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final albums = _filteredAlbums;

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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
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
                                  '${albums.length} saved albums',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PressableScaleButton(
                          pressedScale: 0.92,
                          onTap: () =>
                              setState(() => _isGridView = !_isGridView),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.primaryContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isGridView
                                      ? Icons.format_list_bulleted_rounded
                                      : Icons.grid_view_rounded,
                                  size: 14,
                                  color: DundaColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _isGridView ? 'List' : 'Grid',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    if (_isGridView)
                      _buildAlbumGrid(albums)
                    else
                      for (int i = 0; i < albums.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _buildAlbumListRow(albums[i]),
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
                      'Albums',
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
          hintText: 'Search albums or artists...',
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

  Widget _buildAlbumGrid(List<DundaAlbumData> albums) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth >= 600 ? 3 : 2;
        const double spacing = 12;
        final double width =
            (constraints.maxWidth - (cols - 1) * spacing) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: 16,
          children: [
            for (final album in albums)
              SizedBox(
                width: width,
                child: PressableScaleButton(
                  pressedScale: 0.97,
                  onTap: () => _openAlbum(album),
                  child: Container(
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _cardShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            SizedBox(
                              width: width,
                              height: width * 0.88,
                              child: Image.network(
                                album.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: DundaColors.primaryContainer,
                                  child: const Icon(
                                    Icons.album_rounded,
                                    color: DundaColors.secondary,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: DundaColors.surface
                                      .withValues(alpha: 0.92),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.14),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: DownloadOfflineIcon(
                                  size: 18,
                                  buttonSize: 30,
                                  color: DundaColors.onSurface,
                                  isDownloaded:
                                      _appState.isAlbumDownloaded(album.id),
                                  onToggle: () {
                                    final wasDownloaded =
                                        _appState.isAlbumDownloaded(album.id);
                                    _appState.toggleDownloadAlbum(
                                      album.id,
                                      trackTitles:
                                          album.tracks.map((t) => t.title),
                                    );
                                    showDundaToast(
                                      context,
                                      wasDownloaded
                                          ? 'Removed "${album.title}" from downloads'
                                          : 'Downloaded "${album.title}" & added to Library',
                                    );
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Tooltip(
                                message:
                                    'Play entire ${album.isSingle ? 'single' : 'album'}',
                                child: PressableScaleButton(
                                  pressedScale: 0.90,
                                  onTap: () => _playAlbum(album),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: DundaColors.secondary,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.28),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: DundaColors.onPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      album.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: DundaTypography.titleSm(
                                        color: DundaColors.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${album.artist} • ${album.year}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: DundaTypography.bodySm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AddToLibraryIcon(
                                isInLibrary:
                                    _appState.isAlbumInLibrary(album.id),
                                onAdd: () =>
                                    _appState.addAlbumToLibrary(album.id),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAlbumListRow(DundaAlbumData album) {
    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => _openAlbum(album),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _cardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.network(
                  album.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: DundaColors.primaryContainer,
                    child: const Icon(
                      Icons.album_rounded,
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
                    album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${album.artist} • ${album.trackCount} tracks • ${album.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            AddToLibraryIcon(
              isInLibrary: _appState.isAlbumInLibrary(album.id),
              onAdd: () => _appState.addAlbumToLibrary(album.id),
            ),
            DownloadOfflineIcon(
              size: 19,
              buttonSize: 30,
              isDownloaded: _appState.isAlbumDownloaded(album.id),
              onToggle: () {
                final wasDownloaded = _appState.isAlbumDownloaded(album.id);
                _appState.toggleDownloadAlbum(
                  album.id,
                  trackTitles: album.tracks.map((t) => t.title),
                );
                showDundaToast(
                  context,
                  wasDownloaded
                      ? 'Removed "${album.title}" from downloads'
                      : 'Downloaded "${album.title}" & added to Library',
                );
              },
            ),
            const SizedBox(width: 4),
            Tooltip(
              message: 'Play entire ${album.isSingle ? 'single' : 'album'}',
              child: PressableScaleButton(
                pressedScale: 0.90,
                onTap: () => _playAlbum(album),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: DundaColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: DundaColors.onPrimary,
                    size: 20,
                  ),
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
