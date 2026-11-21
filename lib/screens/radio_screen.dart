import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../widgets/dunda_motion.dart';
import 'radio_station_screen.dart';

class DundaRadioScreen extends StatefulWidget {
  const DundaRadioScreen({super.key});

  @override
  State<DundaRadioScreen> createState() => _DundaRadioScreenState();
}

class _DundaRadioScreenState extends State<DundaRadioScreen>
    with SingleTickerProviderStateMixin {
  final RadioFavoritesController _radioFavorites =
      RadioFavoritesController.instance;
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final RadioApiService _radioApi = const RadioApiService();
  late final AnimationController _pulseController;
  final PageController _heroPageController = PageController();
  Timer? _heroAutoSlideTimer;
  int _heroPageIndex = 0;

  List<RadioStationModel> _stations = RadioApiService.cachedStations;
  bool _isLoading = RadioApiService.cachedStations.isEmpty;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _radioAudio.addListener(_onStateChanged);
    _radioFavorites.addListener(_onStateChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _ensureHeroAutoSlide();
    _loadStationsFromWorker();
  }

  List<RadioStationModel> get _heroStations {
    final source = _filteredStations.isNotEmpty ? _filteredStations : _stations;
    return source.take(8).toList();
  }

  void _ensureHeroAutoSlide() {
    if (_heroAutoSlideTimer != null || _heroStations.length <= 1) return;
    _heroAutoSlideTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted || !_heroPageController.hasClients) return;
      final slides = _heroStations;
      if (slides.length <= 1) return;
      final next = (_heroPageIndex + 1) % slides.length;
      _heroPageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  Future<void> _loadStationsFromWorker({bool forceRefresh = false}) async {
    if (_stations.isEmpty && mounted) {
      setState(() => _isLoading = true);
    }
    var receivedAny = false;
    await for (final stations
        in _radioApi.watchStations(forceRefresh: forceRefresh)) {
      if (!mounted) return;
      receivedAny = true;
      final dynamicCats = RadioApiService.allCategoriesFor(stations);
      setState(() {
        _stations = stations;
        _isLoading = false;
        _heroPageIndex = 0;
        if (_selectedCategory != 'All' &&
            !dynamicCats.any(
              (c) => c.toLowerCase() == _selectedCategory.toLowerCase(),
            )) {
          _selectedCategory = 'All';
        }
      });
      _ensureHeroAutoSlide();
    }
    if (mounted && !receivedAny) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _heroAutoSlideTimer?.cancel();
    _heroPageController.dispose();
    _radioAudio.removeListener(_onStateChanged);
    _radioFavorites.removeListener(_onStateChanged);
    _pulseController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  List<RadioStationModel> get _filteredStations {
    if (_selectedCategory == 'All') return _stations;
    final target = _selectedCategory.toLowerCase();
    return _stations
        .where((s) => s.categories.any((c) => c.toLowerCase() == target))
        .toList();
  }

  void _openStationPlayer(
    RadioStationModel station,
    List<RadioStationModel> playlist,
  ) {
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
  }

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;
    final activeStation = _radioAudio.state.currentStation;

    return Scaffold(
      backgroundColor: p.surface,
      body: Stack(
        children: [
          _buildBody(topPadding, bottomPadding, activeStation != null),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(topPadding),
          ),
          if (activeStation != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomPadding + 16,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _buildFloatingMiniPlayer(activeStation),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(
    double topPadding,
    double bottomPadding,
    bool hasMiniPlayer,
  ) {
    if (_isLoading && _stations.isEmpty) {
      return _buildLoadingPlaceholders(topPadding, bottomPadding);
    }

    if (_stations.isEmpty) {
      return _buildEmptyPlaceholder(topPadding, bottomPadding);
    }

    final filtered = _filteredStations;
    final heroStations = _heroStations;
    final topStations = _stations.take(10).toList();
    final recentStations = RadioApiService.recentlyAddedFor(_stations).take(10).toList();
    final genreEntries = _groupedByCategory();

    return RefreshIndicator(
      color: DundaColors.primary,
      onRefresh: () => _loadStationsFromWorker(forceRefresh: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(height: topPadding + 64),
          ),
          SliverToBoxAdapter(
            child: _buildFeaturedHeroCarousel(heroStations, filtered),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildCategoryFilterRow(),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildTopStationsSection(topStations),
            ),
          ),
          if (_selectedCategory == 'All' && recentStations.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildTopStationsSection(
                  recentStations,
                  sectionTitle: 'RECENTLY ADDED',
                  showNewBadge: true,
                ),
              ),
            ),
          ],
          if (_selectedCategory == 'All' && genreEntries.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: bottomPadding + (hasMiniPlayer ? 112 : 32),
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entry = genreEntries[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: _buildGenreRowSection(
                        category: entry.key,
                        stations: entry.value,
                        accentIndex: index,
                      ),
                    );
                  },
                  childCount: genreEntries.length,
                ),
              ),
            ),
          ] else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: DundaColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${_selectedCategory.toUpperCase()} (${filtered.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No stations in $_selectedCategory.',
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  bottomPadding + (hasMiniPlayer ? 112 : 32),
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final station = filtered[index];
                      final isCurrent =
                          _radioAudio.state.currentStation?.id == station.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _StationRowTile(
                          station: station,
                          isActive: isCurrent,
                          onTap: () => _openStationPlayer(station, filtered),
                        ),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingPlaceholders(double topPadding, double bottomPadding) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        topPadding + 76,
        20,
        bottomPadding + 32,
      ),
      children: [
        const DundaShimmer(
          height: 240,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        const SizedBox(height: 20),
        Row(
          children: List.generate(
            4,
            (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                child: const DundaShimmer(
                  height: 34,
                  borderRadius: BorderRadius.all(Radius.circular(9999)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        ...List.generate(
          6,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: DundaShimmer(
              height: 76,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyPlaceholder(double topPadding, double bottomPadding) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          28,
          topPadding + 64,
          28,
          bottomPadding + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                shape: BoxShape.circle,
                boxShadow: DundaElevation.cardLow,
              ),
              child: const Icon(
                Icons.radio_rounded,
                size: 34,
                color: DundaColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load radio stations',
              textAlign: TextAlign.center,
              style: DundaTypography.headlineMd(
                color: DundaColors.onSurface,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              RadioApiService.lastError != null
                  ? 'Could not reach the radio service (${RadioApiService.lastError}).'
                  : 'Check your internet connection and tap Retry to fetch live stations.',
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodyMd(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: _loadStationsFromWorker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'RETRY',
                  style: DundaTypography.labelMd(
                    color: DundaColors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: DundaColors.surface.withValues(alpha: 0.88),
            boxShadow: DundaElevation.cardLow,
          ),
          padding: EdgeInsets.only(top: topPadding),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _goBack,
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: DundaColors.onSurface,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Radio',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineLg(
                        color: DundaColors.onSurface,
                      ).copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    key: const Key('radio_refresh_button'),
                    pressedScale: 0.92,
                    onTap: () => _loadStationsFromWorker(forceRefresh: true),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.refresh_rounded,
                        color: DundaColors.onSurface,
                        size: 22,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _openCategoriesSheet,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.category_rounded,
                        color: _selectedCategory == 'All'
                            ? DundaColors.onSurface
                            : DundaColors.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: () => _openStationSheet(
                      stations: _radioFavorites.favorites,
                      hintText: 'Search favorites…',
                      emptyMessage: 'No favorite stations yet',
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.favorite_outline_rounded,
                        color: DundaColors.onSurface,
                        size: 22,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: () => _openStationSheet(
                      stations: _stations,
                      hintText: 'Search stations…',
                      emptyMessage: 'No stations found',
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.search_rounded,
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

  static const String _defaultHeroBackdropUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrqwgOmT5DXzErHFXIBiMFffnJGMwVeEsY03ansOhyY0r3eFNZBwwIPuwaEUY3mFAO5MqaAEPUF-nVpi6kZ9m5G0mImOJvouKK_wO7_MRCy2RB2kDMI12PWLt8xKQR7UDPvK4sWg1K_Cw39BmLYmwHOsQBDXLP-OsYOiqpiV7AN-MDrKSR3Yp-iIS8e8d_bSNyNDssgBcGYCpMeV4lk9GTY26k7418vlTDUMegk5r6hUGSbe6PvNm3chliJThPl0lxu9e5rrewnQ';

  Widget _buildFeaturedHeroCarousel(
    List<RadioStationModel> heroStations,
    List<RadioStationModel> playlist,
  ) {
    if (heroStations.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 420,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _heroPageController,
            itemCount: heroStations.length,
            onPageChanged: (index) {
              if (mounted) setState(() => _heroPageIndex = index);
            },
            itemBuilder: (context, index) {
              return _buildFeaturedHero(heroStations[index], playlist);
            },
          ),
          if (heroStations.length > 1)
            Positioned(
              right: 20,
              bottom: 14,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(heroStations.length, (i) {
                  final active = i == (_heroPageIndex % heroStations.length);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(left: 5),
                    width: active ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? DundaColors.primary
                          : DundaColors.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeaturedHero(
    RadioStationModel featured,
    List<RadioStationModel> playlist,
  ) {
    final isFav = _radioFavorites.isFavorite(featured.id);
    final isCurrent = _radioAudio.state.currentStation?.id == featured.id;
    final isPlaying = isCurrent && _radioAudio.state.isPlaying;
    final heroUrl = (featured.imageUrl.startsWith('http://') ||
            featured.imageUrl.startsWith('https://'))
        ? featured.imageUrl
        : _defaultHeroBackdropUrl;

    return SizedBox(
      height: 420,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0, //
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0, 0, 0, 0.65, 0,
            ]),
            child: featured.imageUrl.trim().startsWith('assets/')
                ? Image.asset(
                    featured.imageUrl.trim(),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const DundaNetworkImage(
                      url: _defaultHeroBackdropUrl,
                      fit: BoxFit.cover,
                    ),
                  )
                : DundaNetworkImage(
                    url: heroUrl,
                    fit: BoxFit.cover,
                  ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  DundaColors.surface.withValues(alpha: 0.15),
                  DundaColors.surface.withValues(alpha: 0.85),
                  DundaColors.surface,
                ],
                stops: const [0.0, 0.70, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        return Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: DundaColors.error.withValues(
                              alpha: 0.55 + 0.45 * _pulseController.value,
                            ),
                            shape: BoxShape.circle,
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'FEATURED STATION',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  featured.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.displayLgMobile(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    height: 1.02,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    Text(
                      featured.frequency,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: DundaColors.outlineVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      featured.subtitle,
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurfaceVariant,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                DundaHeroBannerActionRow(
                  primary: DundaBannerButton(
                    label: isPlaying ? 'NOW PLAYING' : 'LISTEN NOW',
                    icon: isPlaying
                        ? Icons.graphic_eq_rounded
                        : Icons.play_arrow_rounded,
                    isPrimary: true,
                    onTap: () => _openStationPlayer(featured, playlist),
                  ),
                  secondary: DundaBannerButton(
                    label: isFav ? 'SAVED' : 'MY LIST',
                    isActive: isFav,
                    onTap: () => _radioFavorites.toggle(featured),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopStationsSection(
    List<RadioStationModel> stations, {
    String sectionTitle = 'TOP STATIONS',
    bool showNewBadge = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(
                color: DundaColors.primary,
                width: 4,
              ),
            ),
          ),
          child: Text(
            sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.headlineLg(
              color: DundaColors.onSurface,
            ).copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 244,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: stations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final station = stations[index];
              final isSelected =
                  _radioAudio.state.currentStation?.id == station.id;
              return PressableScaleButton(
                pressedScale: 0.96,
                onTap: () => _openStationPlayer(station, _stations),
                child: SizedBox(
                  width: 180,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: isSelected
                                ? DundaElevation.emeraldGlow(
                                    alpha: 0.22,
                                    blur: 20,
                                  )
                                : DundaElevation.cardLow,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _StationLogo(
                                station: station,
                                size: 180,
                                borderRadius: 14,
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerHighest
                                        .withValues(alpha: 0.8),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    showNewBadge
                                        ? 'NEW • ${station.category.toUpperCase()}'
                                        : station.category.toUpperCase(),
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(fontSize: 9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        station.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _categoryIcon(String category) {
    final c = category.toLowerCase();
    if (c == 'all') return Icons.radio_rounded;
    if (c.contains('sport')) return Icons.sports_soccer_rounded;
    if (c.contains('news') || c.contains('talk')) return Icons.newspaper_rounded;
    if (c.contains('hip') || c.contains('rap') || c.contains('urban') || c.contains('r&b')) {
      return Icons.bolt_rounded;
    }
    if (c.contains('electronic') || c.contains('dance') || c.contains('house')) {
      return Icons.graphic_eq_rounded;
    }
    if (c.contains('jazz') || c.contains('ambient') || c.contains('chill')) {
      return Icons.nights_stay_outlined;
    }
    if (c.contains('classical')) return Icons.piano_rounded;
    if (c.contains('gospel') || c.contains('christian')) {
      return Icons.church_outlined;
    }
    if (c.contains('latin') || c.contains('regional') || c.contains('world')) {
      return Icons.public_rounded;
    }
    if (c.contains('rock') || c.contains('indie') || c.contains('alt')) {
      return Icons.audiotrack_rounded;
    }
    if (c.contains('country') || c.contains('folk')) {
      return Icons.music_note_rounded;
    }
    if (c == 'music' || c.contains('top') || c.contains('pop') || c.contains('hits')) {
      return Icons.music_note_rounded;
    }
    return Icons.podcasts_rounded;
  }

  List<MapEntry<String, List<RadioStationModel>>> _groupedByCategory() {
    final map = <String, List<RadioStationModel>>{};
    final displayNames = <String, String>{};

    for (final cat in RadioApiService.cachedCategories) {
      final clean = cat.trim();
      if (clean.isEmpty || clean.toLowerCase() == 'all') continue;
      final key = clean.toLowerCase();
      displayNames.putIfAbsent(key, () => clean);
      map.putIfAbsent(key, () => []);
    }

    for (final s in _stations) {
      for (final rawCat in s.categories) {
        final cat = rawCat.trim().isEmpty ? 'Live' : rawCat.trim();
        final key = cat.toLowerCase();
        displayNames.putIfAbsent(key, () => cat);
        map.putIfAbsent(key, () => []).add(s);
      }
    }

    final entries = map.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => MapEntry(displayNames[e.key]!, e.value))
        .toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
    return entries;
  }

  Widget _buildGenreRowSection({
    required String category,
    required List<RadioStationModel> stations,
    required int accentIndex,
  }) {
    const accents = [
      DundaColors.secondary,
      DundaColors.primary,
      DundaColors.tertiary,
      DundaColors.primaryFixedDim,
    ];
    final accent = accents[accentIndex % accents.length];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 16,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _selectedCategory = category),
                child: Text(
                  'See All (${stations.length})',
                  style: DundaTypography.labelMd(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 194,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            itemCount: stations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final station = stations[index];
              final isSelected =
                  _radioAudio.state.currentStation?.id == station.id;
              return PressableScaleButton(
                pressedScale: 0.97,
                onTap: () => _openStationPlayer(station, stations),
                child: Container(
                  width: 192,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? DundaColors.surfaceContainerHigh
                        : DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isSelected
                        ? DundaElevation.cardHigh
                        : DundaElevation.cardLow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        height: 90,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _StationLogo(
                              station: station,
                              size: 176,
                              borderRadius: 10,
                            ),
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerLowest
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  station.frequency.toUpperCase(),
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 9),
                                ),
                              ),
                            ),
                            if (station.rating > 0)
                              Positioned(
                                bottom: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerLowest
                                        .withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 11,
                                        color: DundaColors.primary,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        station.rating.toStringAsFixed(1),
                                        style: DundaTypography.labelSm(
                                          color: DundaColors.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ).copyWith(fontSize: 9),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 13.5),
                      ),
                      Text(
                        station.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ).copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              station.category.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ).copyWith(letterSpacing: 0.8, fontSize: 9.5),
                            ),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? DundaColors.primaryContainer
                                  : DundaColors.surfaceContainerHigh,
                            ),
                            child: Icon(
                              isSelected
                                  ? Icons.graphic_eq_rounded
                                  : Icons.play_arrow_rounded,
                              size: 16,
                              color: isSelected
                                  ? DundaColors.onPrimaryContainer
                                  : DundaColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openCategoriesSheet() {
    final grouped = _groupedByCategory();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Radio Categories',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      '${grouped.length} Genres',
                      style: DundaTypography.labelMd(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      tooltip: 'Cancel',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.radio_rounded,
                          color: DundaColors.primary,
                        ),
                        title: Text(
                          'All Stations',
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: Text(
                          '${_stations.length}',
                          style: DundaTypography.labelMd(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                        selected: _selectedCategory == 'All',
                        onTap: () {
                          setState(() => _selectedCategory = 'All');
                          Navigator.of(sheetCtx).pop();
                        },
                      ),
                      for (final entry in grouped)
                        ListTile(
                          leading: Icon(
                            _categoryIcon(entry.key),
                            color: _selectedCategory == entry.key
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                          ),
                          title: Text(
                            entry.key,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: Text(
                            '${entry.value.length}',
                            style: DundaTypography.labelMd(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                          selected: _selectedCategory == entry.key,
                          onTap: () {
                            setState(() => _selectedCategory = entry.key);
                            Navigator.of(sheetCtx).pop();
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DundaColors.onSurface,
                      side: BorderSide(
                        color: DundaColors.outlineVariant.withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Cancel',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilterRow() {
    final cats = <String>[
      'All',
      ...RadioApiService.allCategoriesFor(_stations),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          for (var i = 0; i < cats.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Builder(
              builder: (context) {
                final cat = cats[i];
                final isSelected = cat == _selectedCategory;
                final iconColor = isSelected
                    ? DundaColors.onPrimaryContainer
                    : DundaColors.onSurfaceVariant;
                return PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? DundaColors.primaryContainer
                          : DundaColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: DundaElevation.cardLow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _categoryIcon(cat),
                          size: 16,
                          color: iconColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat,
                          style: DundaTypography.labelMd(
                            color: isSelected
                                ? DundaColors.onPrimaryContainer
                                : DundaColors.onSurface,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  void _openStationSheet({
    required List<RadioStationModel> stations,
    required String hintText,
    required String emptyMessage,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RadioSearchSheet(
        stations: stations,
        hintText: hintText,
        emptyMessage: emptyMessage,
        onSelect: (station) {
          Navigator.of(context).pop();
          _openStationPlayer(station, _stations);
        },
      ),
    );
  }

  Widget _buildFloatingMiniPlayer(RadioStationModel station) {
    final isPlaying = _radioAudio.state.isPlaying;
    final isLoading = _radioAudio.state.isLoading;
    final isFav = _radioFavorites.isFavorite(station.id);

    return GestureDetector(
      key: const Key('radio_mini_player'),
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -120) {
          _radioAudio.playNext();
        } else if (velocity > 120) {
          _radioAudio.playPrevious();
        }
      },
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -180) {
          _openStationPlayer(station, _filteredStations);
        } else if (velocity > 220) {
          _radioAudio.stop();
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHighest.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: DundaColors.surfaceDim.withValues(alpha: 0.75),
                width: 1,
              ),
              boxShadow: DundaElevation.cardHigh,
            ),
            child: Row(
              children: [
                _StationLogo(
                  station: station,
                  size: 46,
                  borderRadius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openStationPlayer(station, _filteredStations),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          station.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelMd(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _radioAudio.state.isError
                              ? (_radioAudio.state.errorMessage ??
                                  'Stream unavailable')
                              : isLoading
                                  ? 'Connecting…'
                                  : 'Live Now • ${station.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: _radioAudio.state.isError
                                ? DundaColors.error
                                : DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _MiniRadioWave(isPlaying: isPlaying),
                const SizedBox(width: 4),
                PressableScaleButton(
                  pressedScale: 0.90,
                  onTap: _radioAudio.togglePlayPause,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: DundaColors.onSurface,
                      size: 22,
                    ),
                  ),
                ),
                PressableScaleButton(
                  pressedScale: 0.90,
                  onTap: () => _radioFavorites.toggle(station),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      isFav
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      color:
                          isFav ? DundaColors.secondary : DundaColors.onSurface,
                      size: 20,
                    ),
                  ),
                ),
                PressableScaleButton(
                  pressedScale: 0.90,
                  onTap: _radioAudio.stop,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.close_rounded,
                      color: DundaColors.onSurface,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StationRowTile extends StatelessWidget {
  final RadioStationModel station;
  final bool isActive;
  final VoidCallback onTap;

  const _StationRowTile({
    required this.station,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScaleButton(
      pressedScale: 0.98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? DundaColors.surfaceContainerHigh
              : DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          boxShadow:
              isActive ? DundaElevation.cardHigh : DundaElevation.cardLow,
        ),
        child: Row(
          children: [
            _StationLogo(
              station: station,
              size: 54,
              borderRadius: 14,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    station.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? DundaColors.primary
                    : DundaColors.surfaceContainerHigh,
              ),
              child: Icon(
                isActive ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                color: isActive ? DundaColors.onPrimary : DundaColors.onSurface,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a station's logo from a valid network URL, or a vibrant
/// deterministic monogram badge when no remote logo URL is available.
class _StationLogo extends StatelessWidget {
  final RadioStationModel station;
  final double size;
  final double borderRadius;

  static const List<List<Color>> _palettes = [
    [Color(0xFFE9E900), Color(0xFFB5B500)],
    [Color(0xFF3B28CC), Color(0xFF6A4DFF)],
    [Color(0xFF0EA5E9), Color(0xFF0369A1)],
    [Color(0xFF10B981), Color(0xFF047857)],
    [Color(0xFFF97316), Color(0xFFC2410C)],
    [Color(0xFFEC4899), Color(0xFFBE185D)],
  ];

  const _StationLogo({
    required this.station,
    required this.size,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final url = station.imageUrl.trim();
    final placeholder = _buildPlaceholder();

    Widget child;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      child = DundaNetworkImage(
        url: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorWidget: placeholder,
      );
    } else if (url.startsWith('assets/')) {
      child = Image.asset(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } else {
      child = placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: child,
      ),
    );
  }

  Widget _buildPlaceholder() {
    final words = station.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? 'FM'
        : words.length == 1
            ? words.first.substring(0, words.first.length >= 2 ? 2 : 1)
            : '${words[0][0]}${words[1][0]}';

    final paletteIndex = station.name.hashCode.abs() % _palettes.length;
    final colors = _palettes[paletteIndex];
    final isLightBg = paletteIndex == 0;
    final fgColor = isLightBg ? const Color(0xFF121212) : Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -size * 0.14,
            bottom: -size * 0.14,
            child: Icon(
              Icons.radio_rounded,
              size: size * 0.62,
              color: fgColor.withValues(alpha: 0.14),
            ),
          ),
          Text(
            initials.toUpperCase(),
            style: DundaTypography.titleSm(
              color: fgColor,
              fontWeight: FontWeight.w900,
            ).copyWith(
              fontSize: size >= 70 ? 22 : 16,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRadioWave extends StatefulWidget {
  final bool isPlaying;
  const _MiniRadioWave({required this.isPlaying});

  @override
  State<_MiniRadioWave> createState() => _MiniRadioWaveState();
}

class _MiniRadioWaveState extends State<_MiniRadioWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (i) {
          final h = widget.isPlaying
              ? 6.0 + (_ctrl.value * 12) * ((i % 2 == 0) ? 1.0 : 0.6)
              : 6.0;
          return Container(
            width: 2.5,
            height: h,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: DundaColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}

class _RadioSearchSheet extends StatefulWidget {
  final List<RadioStationModel> stations;
  final ValueChanged<RadioStationModel> onSelect;
  final String hintText;
  final String emptyMessage;

  const _RadioSearchSheet({
    required this.stations,
    required this.onSelect,
    required this.hintText,
    required this.emptyMessage,
  });

  @override
  State<_RadioSearchSheet> createState() => _RadioSearchSheetState();
}

class _RadioSearchSheetState extends State<_RadioSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  late List<RadioStationModel> _results;

  @override
  void initState() {
    super.initState();
    _results = widget.stations;
    _controller.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _controller.text.toLowerCase().trim();
    setState(() {
      _results = q.isEmpty
          ? widget.stations
          : widget.stations
              .where((s) =>
                  s.name.toLowerCase().contains(q) ||
                  s.frequency.toLowerCase().contains(q) ||
                  s.subtitle.toLowerCase().contains(q) ||
                  s.category.toLowerCase().contains(q))
              .toList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: DundaColors.outlineVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: DundaTypography.bodyMd(color: DundaColors.onSurface),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle:
                    DundaTypography.bodyMd(color: DundaColors.onSurfaceVariant),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: DundaColors.onSurfaceVariant,
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: DundaColors.onSurfaceVariant,
                          size: 18,
                        ),
                        onPressed: _controller.clear,
                      )
                    : null,
                filled: true,
                fillColor: DundaColors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${_results.length} station${_results.length == 1 ? '' : 's'}',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Text(
                      widget.emptyMessage,
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final s = _results[i];
                      return ListTile(
                        onTap: () => widget.onSelect(s),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: DundaColors.surfaceContainerLow,
                        leading: _StationLogo(
                          station: s,
                          size: 44,
                          borderRadius: 8,
                        ),
                        title: Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodyMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          s.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.play_circle_outline_rounded,
                          color: DundaColors.primary,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
