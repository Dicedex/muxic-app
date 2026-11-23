import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import 'podcast_player_screen.dart';
import 'podcast_show_screen.dart';

/// Library Sub-Screen: Saved Podcasts & Episodes (shows only items saved to Library).
class DundaLibraryPodcastsScreen extends StatefulWidget {
  const DundaLibraryPodcastsScreen({super.key});

  @override
  State<DundaLibraryPodcastsScreen> createState() =>
      _DundaLibraryPodcastsScreenState();
}

class _DundaLibraryPodcastsScreenState
    extends State<DundaLibraryPodcastsScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';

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

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final q = _searchQuery.trim().toLowerCase();
    final savedItems = _appState.savedPodcasts
        .where(
          (item) =>
              q.isEmpty ||
              item.title.toLowerCase().contains(q) ||
              item.hostOrShow.toLowerCase().contains(q) ||
              item.category.toLowerCase().contains(q),
        )
        .toList();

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
                left: 16,
                right: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isSearchOpen) ...[
                    _buildSearchField(p),
                    const SizedBox(height: 14),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${savedItems.length} ${savedItems.length == 1 ? 'saved podcast' : 'saved podcasts'}',
                      style: DundaTypography.labelMd(
                        color: p.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (savedItems.isEmpty)
                    _buildEmptyState(p)
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: p.border.withValues(alpha: 0.75)),
                        boxShadow: p.cardShadow,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < savedItems.length; i++) ...[
                            _buildPodcastRow(p, savedItems[i]),
                            if (i < savedItems.length - 1)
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
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildHeader(topPadding, p),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: const DundaMiniPlayer(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DundaBottomNavBar(
              activeTab: 'library',
              bottomPadding: bottomPadding,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPadding, DundaPalette p) {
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 20, color: p.onSurface),
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        Navigator.of(context).pushReplacementNamed('/library');
                      }
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Saved Podcasts',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineLg(color: p.onSurface)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isSearchOpen
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      size: 22,
                      color: p.onSurface,
                    ),
                    onPressed: () {
                      setState(() {
                        _isSearchOpen = !_isSearchOpen;
                        if (!_isSearchOpen) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(DundaPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border.withValues(alpha: 0.75)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: DundaTypography.bodyMd(color: p.onSurface),
        decoration: InputDecoration(
          hintText: 'Filter saved podcasts',
          hintStyle: DundaTypography.bodyMd(color: p.onSurfaceVariant),
          prefixIcon:
              Icon(Icons.search_rounded, color: p.onSurfaceVariant, size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        ),
      ),
    );
  }

  Widget _buildEmptyState(DundaPalette p) {
    return Container(
      key: const Key('library_podcasts_empty'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border.withValues(alpha: 0.75)),
      ),
      child: Column(
        children: [
          Icon(Icons.podcasts_rounded, size: 40, color: p.onSurfaceVariant),
          const SizedBox(height: 10),
          Text(
            'No saved podcasts yet',
            style: DundaTypography.titleSm(
              color: p.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Save shows or episodes from Podcasts to keep them in your Library.',
            textAlign: TextAlign.center,
            style: DundaTypography.bodySm(color: p.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          PressableScaleButton(
            pressedScale: 0.96,
            onTap: () => Navigator.of(context).pushNamed('/podcasts'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                'Browse Podcasts',
                style: DundaTypography.labelMd(
                  color: DundaColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodcastRow(DundaPalette p, DundaLibraryPodcastItem item) {
    return PressableScaleButton(
      pressedScale: 0.99,
      onTap: () {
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
              child: item.imageUrl.startsWith('http')
                  ? DundaNetworkImage(
                      url: item.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: Icon(Icons.podcasts_rounded,
                          size: 22, color: p.accent),
                    )
                  : Icon(Icons.podcasts_rounded, size: 22, color: p.accent),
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
                      color: p.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.hostOrShow} • ${item.durationLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('remove_saved_podcast_${item.id}'),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: () => _appState.toggleSavePodcast(item.id),
              icon: Icon(Icons.check_rounded, size: 20, color: p.accent),
            ),
          ],
        ),
      ),
    );
  }
}
