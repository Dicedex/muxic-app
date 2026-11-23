import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';
import 'album_detail_screen.dart';

class DundaCatalogEntry {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String category;

  const DundaCatalogEntry({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.category = 'Tracks',
  });
}

class DundaCreatorCatalogEntry {
  final String name;
  final String role;
  final String creditsLabel;
  final String imageUrl;

  const DundaCreatorCatalogEntry({
    required this.name,
    required this.role,
    required this.creditsLabel,
    required this.imageUrl,
  });
}

/// Destination screen for Creator Catalog & "See All" sections across Home, Explore & Artist Hub.
class DundaCreatorCatalogScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<DundaCatalogEntry> entries;
  final List<DundaCreatorCatalogEntry> creators;

  const DundaCreatorCatalogScreen({
    super.key,
    required this.title,
    this.subtitle = 'Curated Releases & Creators',
    this.entries = const [],
    this.creators = const [],
  });

  @override
  State<DundaCreatorCatalogScreen> createState() =>
      _DundaCreatorCatalogScreenState();
}

class _DundaCreatorCatalogScreenState extends State<DundaCreatorCatalogScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchOpen = false;
  String _searchQuery = '';
  String _selectedFilter = 'All';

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

  List<String> get _filterTabs {
    final cats = <String>{'All'};
    for (final e in widget.entries) {
      cats.add(e.category);
    }
    if (widget.creators.isNotEmpty) {
      cats.add('Creators');
    }
    return cats.toList();
  }

  List<DundaCatalogEntry> get _filteredEntries {
    if (_selectedFilter == 'Creators') return const [];
    final q = _searchQuery.trim().toLowerCase();
    return widget.entries.where((e) {
      final matchFilter =
          _selectedFilter == 'All' || e.category == _selectedFilter;
      final matchQ = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.subtitle.toLowerCase().contains(q);
      return matchFilter && matchQ;
    }).toList();
  }

  List<DundaCreatorCatalogEntry> get _filteredCreators {
    if (_selectedFilter != 'All' && _selectedFilter != 'Creators') {
      return const [];
    }
    final q = _searchQuery.trim().toLowerCase();
    return widget.creators.where((c) {
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.role.toLowerCase().contains(q);
    }).toList();
  }

  void _openRelease(DundaCatalogEntry entry) {
    final cleanTitle = entry.title.replaceFirst(RegExp(r'^#\d+\s+'), '');
    final release = DundaAlbumData.forRelease(
      title: cleanTitle,
      artist: entry.subtitle.split('•').first.trim(),
      imageUrl: entry.imageUrl,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DundaAlbumDetailScreen(album: release),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final filteredEntries = _filteredEntries;
    final filteredCreators = _filteredCreators;
    final tabs = _filterTabs;

    return Scaffold(
      backgroundColor: DundaPalette.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 72,
                bottom: bottomPadding + 112,
                left: 16,
                right: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isSearchOpen) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: DundaElevation.cardLow,
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style:
                            DundaTypography.bodyMd(color: DundaColors.onSurface),
                        decoration: InputDecoration(
                          hintText: 'Filter ${widget.title.toLowerCase()}…',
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
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (tabs.length > 1) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          for (int i = 0; i < tabs.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            PressableScaleButton(
                              pressedScale: 0.95,
                              onTap: () =>
                                  setState(() => _selectedFilter = tabs[i]),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedFilter == tabs[i]
                                      ? DundaColors.secondary
                                      : DundaColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                  boxShadow: DundaElevation.cardLow,
                                ),
                                child: Text(
                                  tabs[i],
                                  style: DundaTypography.labelMd(
                                    color: _selectedFilter == tabs[i]
                                        ? DundaColors.primary
                                        : DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (filteredCreators.isNotEmpty) ...[
                    _sectionTitle('Producers & Creators'),
                    const SizedBox(height: 10),
                    for (final c in filteredCreators) ...[
                      _buildCreatorCard(c),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 10),
                  ],
                  if (filteredEntries.isNotEmpty) ...[
                    _sectionTitle(widget.title),
                    const SizedBox(height: 10),
                    for (final entry in filteredEntries) ...[
                      _buildCatalogRow(entry),
                      const SizedBox(height: 10),
                    ],
                  ],
                  if (filteredEntries.isEmpty && filteredCreators.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No matching catalog items found.',
                          style: DundaTypography.bodyMd(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopHeader(topPadding),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 10,
            child: const DundaMiniPlayer(
              padding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: DundaColors.secondary, width: 4),
        ),
      ),
      child: Text(
        text,
        style: DundaTypography.headlineMd(color: DundaColors.onSurface)
            .copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildCreatorCard(DundaCreatorCatalogEntry creator) {
    final isFollowed = _appState.isArtistFollowed(creator.name);

    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => Navigator.of(context).pushNamed('/artist'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: DundaElevation.cardLow,
        ),
        child: Row(
          children: [
            ClipOval(
              child: DundaNetworkImage(
                url: creator.imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    creator.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${creator.role} • ${creator.creditsLabel}',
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
            PressableScaleButton(
              pressedScale: 0.94,
              onTap: () => _appState.toggleFollowArtist(creator.name),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isFollowed
                      ? DundaColors.primaryContainer
                      : DundaColors.secondary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  isFollowed ? 'Following' : 'Follow',
                  style: DundaTypography.labelMd(
                    color: isFollowed
                        ? DundaColors.secondary
                        : DundaColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogRow(DundaCatalogEntry entry) {
    final cleanTitle = entry.title.replaceFirst(RegExp(r'^#\d+\s+'), '');

    return PressableScaleButton(
      pressedScale: 0.985,
      onTap: () => _openRelease(entry),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: DundaElevation.cardLow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: DundaNetworkImage(
                url: entry.imageUrl,
                width: 54,
                height: 54,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    entry.subtitle,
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
              size: 19,
              isInLibrary: _appState.isSongInLibrary(cleanTitle),
              onAdd: () => _appState.addSongToLibrary(cleanTitle),
            ),
            DownloadOfflineIcon(
              size: 19,
              buttonSize: 30,
              isDownloaded: _appState.isSongDownloaded(cleanTitle),
              onToggle: () {
                final wasDown = _appState.isSongDownloaded(cleanTitle);
                _appState.toggleDownloadSong(cleanTitle);
                showDundaToast(
                  context,
                  wasDown
                      ? 'Removed "$cleanTitle" from downloads'
                      : 'Downloaded "$cleanTitle" & added to Library',
                );
              },
            ),
            const SizedBox(width: 4),
            PressableScaleButton(
              pressedScale: 0.90,
              onTap: () {
                _appState.playRelease(
                  releaseTitle: cleanTitle,
                  trackTitles: [cleanTitle],
                );
                showDundaToast(context, 'Playing "$cleanTitle"');
              },
              child: Container(
                width: 32,
                height: 32,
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
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surface.withValues(alpha: 0.92),
            boxShadow: DundaElevation.cardLow,
          ),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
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
                        color: DundaColors.onSurface,
                        size: 22,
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
}
