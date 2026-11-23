import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../widgets/dunda_bottom_nav_bar.dart';
import '../widgets/dunda_mini_player.dart';
import '../widgets/dunda_motion.dart';
import 'radio_station_screen.dart';

/// Library Sub-Screen: Saved Radio Stations (shows only favorited/saved stations).
class DundaLibraryRadioScreen extends StatefulWidget {
  const DundaLibraryRadioScreen({super.key});

  @override
  State<DundaLibraryRadioScreen> createState() =>
      _DundaLibraryRadioScreenState();
}

class _DundaLibraryRadioScreenState extends State<DundaLibraryRadioScreen> {
  final RadioFavoritesController _radioFavorites =
      RadioFavoritesController.instance;
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _radioFavorites.addListener(_onStateChanged);
    _radioAudio.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _radioFavorites.removeListener(_onStateChanged);
    _radioAudio.removeListener(_onStateChanged);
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
    final savedStations = _radioFavorites.favorites
        .where(
          (s) =>
              q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q) ||
              s.subtitle.toLowerCase().contains(q),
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
                      '${savedStations.length} ${savedStations.length == 1 ? 'saved station' : 'saved stations'}',
                      style: DundaTypography.labelMd(
                        color: p.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (savedStations.isEmpty)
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
                          for (int i = 0; i < savedStations.length; i++) ...[
                            _buildStationRow(p, savedStations[i], savedStations),
                            if (i < savedStations.length - 1)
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
                      'Saved Radio',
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
          hintText: 'Filter saved radio stations',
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
      key: const Key('library_radio_empty'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border.withValues(alpha: 0.75)),
      ),
      child: Column(
        children: [
          Icon(Icons.radio_rounded, size: 40, color: p.onSurfaceVariant),
          const SizedBox(height: 10),
          Text(
            'No saved radio stations yet',
            style: DundaTypography.titleSm(
              color: p.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap MY LIST or heart on any station in Radio to save it to your Library.',
            textAlign: TextAlign.center,
            style: DundaTypography.bodySm(color: p.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          PressableScaleButton(
            pressedScale: 0.96,
            onTap: () => Navigator.of(context).pushNamed('/radio'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                'Browse Radio',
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

  Widget _buildStationRow(
    DundaPalette p,
    RadioStationModel station,
    List<RadioStationModel> playlist,
  ) {
    return PressableScaleButton(
      pressedScale: 0.99,
      onTap: () {
        _radioAudio.play(station, playlist);
        Navigator.of(context).push(
          DundaRadioStationScreen.buildRoute(
            stationId: station.id,
            stationName: station.name,
            frequency: station.frequency,
            showTitle: station.subtitle,
            imageUrl: station.imageUrl,
            streamUrl: station.streamUrl,
            playlist: playlist,
          ),
        );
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
              child: station.imageUrl.startsWith('http')
                  ? DundaNetworkImage(
                      url: station.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: Icon(Icons.radio_rounded,
                          size: 22, color: p.accent),
                    )
                  : station.imageUrl.isNotEmpty
                      ? Image.asset(
                          station.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.radio_rounded,
                            size: 22,
                            color: p.accent,
                          ),
                        )
                      : Icon(Icons.radio_rounded, size: 22, color: p.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: p.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${station.category} • ${station.subtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(color: p.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('remove_saved_radio_${station.id}'),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: () => _radioFavorites.toggle(station),
              icon: Icon(Icons.check_rounded, size: 20, color: p.accent),
            ),
          ],
        ),
      ),
    );
  }
}
