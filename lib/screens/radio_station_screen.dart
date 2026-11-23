import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';

/// Full-screen Live Radio Player styled to match Dunda's Spotify / Apple Music /
/// Deezer Now Playing interface, with interactive slide-down-to-collapse,
/// horizontal artwork swipe between stations, and live stream playback.
class DundaRadioStationScreen extends StatefulWidget {
  final String? stationId;
  final String stationName;
  final String frequency;
  final String showTitle;
  final String hosts;
  final String imageUrl;
  final String streamUrl;
  final List<RadioStationModel>? playlist;

  const DundaRadioStationScreen({
    super.key,
    this.stationId,
    this.stationName = 'Live Radio',
    this.frequency = 'Live FM',
    this.showTitle = 'Live Broadcast',
    this.hosts = 'Streaming Live',
    this.imageUrl = _defaultHeroImageUrl,
    this.streamUrl = '',
    this.playlist,
  });

  static const String _defaultHeroImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrqwgOmT5DXzErHFXIBiMFffnJGMwVeEsY03ansOhy0r3eFNZBwwIPuwaEU3mFAO5MqaAEPUF-nVpi6kZ9m5G0mImOJvouKK_wO7_MRCy2RB2kDMI12PWLt8xKQR7UDPvK4sWg1K_Cw39BmLYmwHOsQBDXLP-OsYOiqpiV7AN-MDrKSR3Yp-iIS8e8d_bSNyNDssgBcGYCpMeV4lk9GTY26k7418vlTDUMegk5r6hUGSbe6PvNm3chliJThPl0lxu9e5rrewnQ';

  /// Slide-up / slide-down route matching Now Playing.
  static Route<void> buildRoute({
    String? stationId,
    String stationName = 'Live Radio',
    String frequency = 'Live FM',
    String showTitle = 'Live Broadcast',
    String hosts = 'Streaming Live',
    String imageUrl = _defaultHeroImageUrl,
    String streamUrl = '',
    List<RadioStationModel>? playlist,
  }) {
    return PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => DundaRadioStationScreen(
        stationId: stationId,
        stationName: stationName,
        frequency: frequency,
        showTitle: showTitle,
        hosts: hosts,
        imageUrl: imageUrl,
        streamUrl: streamUrl,
        playlist: playlist,
      ),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  @override
  State<DundaRadioStationScreen> createState() =>
      _DundaRadioStationScreenState();
}

class _DundaRadioStationScreenState extends State<DundaRadioStationScreen>
    with TickerProviderStateMixin {
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final RadioFavoritesController _radioFavorites =
      RadioFavoritesController.instance;
  final RadioApiService _radioApi = const RadioApiService();
  final ScrollController _scrollController = ScrollController();

  late final PageController _artworkPageController;
  late final AnimationController _waveController;
  late final AnimationController _snapBackController;

  static const List<RadioStationModel> _fallbackStations = [
    RadioStationModel(
      id: 'hot_fm_live',
      name: 'Hot 87.7 FM',
      frequency: '87.7 FM',
      subtitle: 'Breakfast Vibe & Top Zed Cuts',
      imageUrl: DundaRadioStationScreen._defaultHeroImageUrl,
      streamUrl: '',
    ),
    RadioStationModel(
      id: 'phoenix_fm_live',
      name: 'Radio Phoenix',
      frequency: '89.5 FM',
      subtitle: 'Golden Oldies & Mid-Morning Show',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      streamUrl: '',
    ),
    RadioStationModel(
      id: 'flava_fm_live',
      name: 'Flava FM',
      frequency: '87.7 CB',
      subtitle: 'Copperbelt Non-Stop Hip-Hop',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
      streamUrl: '',
    ),
    RadioStationModel(
      id: 'money_fm_live',
      name: 'Money FM',
      frequency: '93.7 FM',
      subtitle: 'Drive Time Afro-Fusion & Talk',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAMGhGqtfB4EDWNM5dJeDeouQA5WeuyYEd9APmPbj-_YcYeumFJu_UsVPhSSSiuNq9TvttFkt0LNyumLm_wCo0XkVpZQk-T9bmrOT1Et4Dvxz13Cficf2R6PZehJGbQfUHPfh6H-jDYRqBHjw0xlrwI87t3yvkeJzJ9waS6WTe6ACWnxEx48w72wGP_pC8fEGgRjeI_BwQzckc3Wb72vVKecb0s3LzPRahqPLKwFRs',
      streamUrl: '',
    ),
  ];

  bool _isMuted = false;
  bool _showAllQueue = false;
  double _dragOffsetY = 0.0;
  double _snapStartY = 0.0;
  Offset? _pointerDownPosition;
  DateTime? _pointerDownTime;
  bool _isDraggingSheetDown = false;
  bool _isHandleDragActive = false;
  bool _isDismissing = false;

  static const List<double> _wavePhases = [
    0.1,
    0.3,
    0.2,
    0.5,
    0.4,
    0.6,
    0.2,
    0.8,
    0.3,
    0.5,
  ];

  @override
  void initState() {
    super.initState();
    _artworkPageController = PageController(
      initialPage: _activeStationIndex,
    );
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (!mounted) return;
        final t = Curves.easeOutCubic.transform(_snapBackController.value);
        setState(() {
          _dragOffsetY = _snapStartY * (1.0 - t);
        });
      });

    _radioAudio.addListener(_onAudioOrFavChanged);
    _radioFavorites.addListener(_onAudioOrFavChanged);

    Future.microtask(() async {
      if (!mounted) return;
      final current = _radioAudio.state.currentStation;
      if (widget.streamUrl.isNotEmpty) {
        final station = _initialStationModel;
        final alreadyActive = current != null &&
            current.id == station.id &&
            (_radioAudio.state.isPlaying || _radioAudio.state.isLoading) &&
            !_radioAudio.state.isError;
        if (!alreadyActive) {
          final playlist = widget.playlist ?? [station];
          _radioAudio.play(station, playlist);
        }
        return;
      }

      if (current != null) return;

      final cached = RadioApiService.cachedStations;
      if (cached.isNotEmpty) {
        _radioAudio.play(cached.first, cached);
        return;
      }

      await for (final stations in _radioApi.watchStations()) {
        if (!mounted || stations.isEmpty) return;
        if (_radioAudio.state.currentStation == null) {
          _radioAudio.play(stations.first, stations);
        }
        break;
      }
    });
  }

  RadioStationModel get _initialStationModel => RadioStationModel(
        id: widget.stationId ??
            widget.stationName.toLowerCase().replaceAll(' ', '_'),
        name: widget.stationName,
        frequency: widget.frequency,
        subtitle: widget.showTitle,
        imageUrl: widget.imageUrl,
        streamUrl: widget.streamUrl,
      );

  RadioStationModel get _activeStation =>
      _radioAudio.state.currentStation ?? _initialStationModel;

  List<RadioStationModel> get _swipeStations {
    final activePlaylist = _radioAudio.state.playlist;
    if (activePlaylist.length > 1) return activePlaylist;
    if (widget.playlist != null && widget.playlist!.length > 1) {
      return widget.playlist!;
    }
    final seed = _activeStation;
    final list = <RadioStationModel>[seed];
    final source = RadioApiService.cachedStations.isNotEmpty
        ? RadioApiService.cachedStations
        : _fallbackStations;
    for (final s in source) {
      if (s.id != seed.id && s.name != seed.name) {
        list.add(s);
      }
    }
    return list;
  }

  int get _activeStationIndex {
    final stations = _swipeStations;
    final idx = stations.indexWhere((s) => s.id == _activeStation.id);
    return idx >= 0 ? idx : 0;
  }

  void _selectStationAt(int index) {
    final stations = _swipeStations;
    if (index < 0 || index >= stations.length) return;
    _radioAudio.play(stations[index], stations);
  }

  bool get _isPlaying => _radioAudio.state.isPlaying;

  void _onAudioOrFavChanged() {
    if (!mounted) return;
    if (_artworkPageController.hasClients) {
      final page = _artworkPageController.page?.round();
      final target = _activeStationIndex;
      if (page != null && page != target) {
        _artworkPageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
    if (_isPlaying) {
      if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
    } else {
      _waveController.stop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _radioAudio.removeListener(_onAudioOrFavChanged);
    _radioFavorites.removeListener(_onAudioOrFavChanged);
    _scrollController.dispose();
    _artworkPageController.dispose();
    _waveController.dispose();
    _snapBackController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/radio');
    }
  }

  void _animateBackToTop() {
    if (_dragOffsetY <= 0) return;
    _snapStartY = _dragOffsetY;
    _snapBackController.forward(from: 0.0);
  }

  void _finishSheetDrag({double velocityY = 0.0}) {
    if (_isDismissing) return;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final threshold = math.min(120.0, screenHeight * 0.18);
    if (_dragOffsetY > threshold || velocityY > 520) {
      _isDismissing = true;
      _dismiss();
    } else {
      _animateBackToTop();
    }
  }

  void _onBodyPointerDown(PointerDownEvent event) {
    if (_isDismissing) return;
    _snapBackController.stop();
    _pointerDownPosition = event.position;
    _pointerDownTime = DateTime.now();
    _isDraggingSheetDown = false;
  }

  void _onBodyPointerMove(PointerMoveEvent event) {
    if (_isDismissing || _isHandleDragActive) return;
    final atTop =
        !_scrollController.hasClients || _scrollController.offset <= 0.5;
    if (!_isDraggingSheetDown) {
      if (!atTop || _pointerDownPosition == null) return;
      final totalDx = (event.position.dx - _pointerDownPosition!.dx).abs();
      final totalDy = event.position.dy - _pointerDownPosition!.dy;
      if (totalDy > 12 && totalDy > totalDx * 1.45) {
        _isDraggingSheetDown = true;
        if (_scrollController.hasClients && _scrollController.offset > 0) {
          _scrollController.jumpTo(0);
        }
      } else {
        return;
      }
    }

    final screenHeight = MediaQuery.sizeOf(context).height;
    setState(() {
      _dragOffsetY = (_dragOffsetY + event.delta.dy).clamp(0.0, screenHeight);
    });
  }

  void _onBodyPointerEnd(Offset? endPosition) {
    if (_isHandleDragActive) return;
    if (_isDraggingSheetDown) {
      double velocityY = 0.0;
      if (endPosition != null &&
          _pointerDownPosition != null &&
          _pointerDownTime != null) {
        final elapsedMs =
            DateTime.now().difference(_pointerDownTime!).inMilliseconds;
        if (elapsedMs > 0) {
          velocityY =
              (endPosition.dy - _pointerDownPosition!.dy) / (elapsedMs / 1000);
        }
      }
      _isDraggingSheetDown = false;
      _pointerDownPosition = null;
      _pointerDownTime = null;
      _finishSheetDrag(velocityY: velocityY);
    } else {
      _pointerDownPosition = null;
      _pointerDownTime = null;
    }
  }

  void _togglePlayback() {
    _radioAudio.togglePlayPause();
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final dragFraction =
        screenHeight > 0 ? (_dragOffsetY / screenHeight).clamp(0.0, 1.0) : 0.0;
    final cornerRadius =
        _dragOffsetY > 0 ? (28.0 * (dragFraction * 4).clamp(0.0, 1.0)) : 0.0;

    final p = DundaPalette.of(context);
    return Scaffold(
      backgroundColor: _dragOffsetY > 0
          ? Colors.black.withValues(alpha: (1.0 - dragFraction) * 0.35)
          : p.surface,
      body: Listener(
        onPointerDown: _onBodyPointerDown,
        onPointerMove: _onBodyPointerMove,
        onPointerUp: (e) => _onBodyPointerEnd(e.position),
        onPointerCancel: (_) => _onBodyPointerEnd(null),
        child: Transform.translate(
          offset: Offset(0, _dragOffsetY),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(cornerRadius),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    p.accent.withValues(alpha: p.isDark ? 0.16 : 0.10),
                    p.surface,
                    p.surface,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
              child: SafeArea(
                top: false,
                bottom: false,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: _isDraggingSheetDown
                      ? const NeverScrollableScrollPhysics()
                      : const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: topPadding + 6,
                    bottom: bottomPadding + 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Dedicated Grab Handle + Header Drag Zone
                          GestureDetector(
                            key: const Key('radio_player_drag_handle'),
                            behavior: HitTestBehavior.translucent,
                            onVerticalDragStart: (_) {
                              _snapBackController.stop();
                              _isHandleDragActive = true;
                            },
                            onVerticalDragUpdate: (details) {
                              if (_isDismissing) return;
                              setState(() {
                                _dragOffsetY =
                                    (_dragOffsetY + details.delta.dy)
                                        .clamp(0.0, screenHeight);
                              });
                            },
                            onVerticalDragEnd: (details) {
                              _isHandleDragActive = false;
                              _finishSheetDrag(
                                velocityY: details.primaryVelocity ?? 0.0,
                              );
                            },
                            onVerticalDragCancel: () {
                              _isHandleDragActive = false;
                              _animateBackToTop();
                            },
                            child: Column(
                              children: [
                                Center(
                                  child: Container(
                                    width: 38,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 6),
                                    decoration: BoxDecoration(
                                      color: DundaColors.onSurfaceVariant
                                          .withValues(alpha: 0.28),
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                  ),
                                ),
                                _buildHeaderBar(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Swipeable Hero Artwork
                          _buildArtworkHero(),
                          const SizedBox(height: 22),

                          // Station Metadata + Live Wave
                          _buildStationMetadata(),
                          const SizedBox(height: 18),

                          // Crisp Transport Controls
                          _buildTransportControls(),
                          const SizedBox(height: 18),

                          // Live Stream Status Banner
                          _buildStreamStatusBar(),
                          const SizedBox(height: 24),

                          // Station Queue
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildStationQueueSection(),
                          ),
                          const SizedBox(height: 24),

                          // About Section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildAboutSection(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    final isFav = _radioFavorites.isFavorite(_activeStation.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _dismiss,
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 28,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'NOW ON AIR',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 1),
                Text(
                  _activeStation.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LibraryToggleButton(
            isInLibrary: isFav,
            onToggle: () {
              final wasFav = isFav;
              _radioFavorites.toggle(_activeStation);
              _showFeedback(
                wasFav
                    ? 'Removed "${_activeStation.name}" from Saved Stations'
                    : 'Saved "${_activeStation.name}" to Library',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkHero() {
    final stations = _swipeStations;
    final activeIdx = _activeStationIndex;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final double size =
                math.min(constraints.maxWidth - 48, 340.0).clamp(180.0, 340.0).toDouble();

            return SizedBox(
              height: size + 24,
              child: PageView.builder(
                key: const Key('radio_artwork_pageview'),
                controller: _artworkPageController,
                physics: const BouncingScrollPhysics(),
                itemCount: stations.length,
                onPageChanged: (index) {
                  if (index != activeIdx) {
                    _selectStationAt(index);
                  }
                },
                itemBuilder: (context, index) {
                  final station = stations[index];
                  final isCurrent = index == activeIdx;
                  final heroUrl = (station.imageUrl.trim().startsWith('http://') ||
                          station.imageUrl.trim().startsWith('https://'))
                      ? station.imageUrl.trim()
                      : DundaRadioStationScreen._defaultHeroImageUrl;

                  return Center(
                    child: AnimatedScale(
                      scale: (isCurrent && _isPlaying) ? 1.0 : 0.93,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: DundaColors.secondary.withValues(
                                alpha: (isCurrent && _isPlaying) ? 0.24 : 0.12,
                              ),
                              blurRadius: (isCurrent && _isPlaying) ? 28 : 14,
                              offset: Offset(0, (isCurrent && _isPlaying) ? 12 : 6),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            station.imageUrl.trim().startsWith('assets/')
                                ? Image.asset(
                                    station.imageUrl.trim(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => DundaNetworkImage(
                                      url: heroUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : DundaNetworkImage(
                                    url: heroUrl,
                                    fit: BoxFit.cover,
                                    errorWidget: Container(
                                      color: DundaColors.primaryContainer,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.radio_rounded,
                                        size: 80,
                                        color: DundaColors.secondary,
                                      ),
                                    ),
                                  ),
                            Positioned(
                              top: 14,
                              left: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.error,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  'LIVE • ${station.frequency}',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.onError,
                                    fontWeight: FontWeight.w800,
                                  ).copyWith(letterSpacing: 1.0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStationMetadata() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _activeStation.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineXl(
                    color: DundaColors.onSurface,
                  ).copyWith(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _radioAudio.state.currentStation != null
                      ? _activeStation.subtitle
                      : widget.showTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.titleSm(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _radioAudio.state.currentStation != null
                      ? _activeStation.frequency
                      : widget.hosts,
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
          SizedBox(
            height: 30,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(5, (index) {
                    final phase = _wavePhases[index];
                    final barHeight = _isPlaying
                        ? 7 +
                            17 *
                                (0.5 +
                                    0.5 *
                                        math.sin((_waveController.value +
                                                phase) *
                                            2 *
                                            math.pi))
                        : 7 + (index % 3) * 3.0;
                    return Container(
                      width: 4,
                      height: barHeight,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: DundaColors.secondary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () => Navigator.of(context).pushReplacementNamed('/radio'),
            child: const SizedBox(
              width: 42,
              height: 42,
              child: Icon(
                Icons.radio_rounded,
                size: 22,
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              final stations = _swipeStations;
              final prev = (_activeStationIndex - 1 + stations.length) %
                  stations.length;
              _selectStationAt(prev);
            },
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.skip_previous_rounded,
                size: 38,
                color: DundaColors.onSurface,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.93,
            onTap: _togglePlayback,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: DundaColors.secondary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: DundaColors.secondary.withValues(alpha: 0.34),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: _radioAudio.state.isLoading
                  ? const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: DundaColors.onPrimary,
                      ),
                    )
                  : Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 38,
                      color: DundaColors.onPrimary,
                    ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              final stations = _swipeStations;
              final next = (_activeStationIndex + 1) % stations.length;
              _selectStationAt(next);
            },
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.skip_next_rounded,
                size: 38,
                color: DundaColors.onSurface,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              setState(() {
                _isMuted = !_isMuted;
                _radioAudio.setVolume(_isMuted ? 0.0 : 0.8);
              });
            },
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(
                _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                size: 22,
                color: _isMuted
                    ? DundaColors.secondary
                    : DundaColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreamStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: _radioAudio.state.isError
            ? () {
                final queue = _radioAudio.state.playlist.isNotEmpty
                    ? _radioAudio.state.playlist
                    : (widget.playlist ?? [_activeStation]);
                _radioAudio.play(_activeStation, queue);
              }
            : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _radioAudio.state.isError
                ? DundaColors.errorContainer
                : DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _radioAudio.state.isError
                      ? DundaColors.error
                      : _radioAudio.state.isLoading
                          ? Colors.orange
                          : _isPlaying
                              ? DundaColors.secondary
                              : DundaColors.outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _radioAudio.state.isError
                      ? (_radioAudio.state.errorMessage ??
                          'Stream unavailable. Tap to retry.')
                      : _radioAudio.state.isLoading
                          ? 'Connecting…'
                          : _isPlaying
                              ? 'Live Stream Active'
                              : 'Stream Paused',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: _radioAudio.state.isError
                        ? DundaColors.error
                        : _isPlaying
                            ? DundaColors.secondary
                            : DundaColors.onSurfaceVariant,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (_radioAudio.state.isError)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.error,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'RETRY',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onError,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationQueueSection() {
    final queue = _radioAudio.state.playlist.isNotEmpty
        ? _radioAudio.state.playlist
        : (widget.playlist ?? const <RadioStationModel>[]);
    final visibleCount = _showAllQueue ? queue.length : math.min(queue.length, 4);
    final visibleItems = queue.take(visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Station Queue',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (queue.length > 4) ...[
              const SizedBox(width: 12),
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () => setState(() => _showAllQueue = !_showAllQueue),
                child: Text(
                  _showAllQueue ? 'SHOW LESS' : 'VIEW ALL (${queue.length})',
                  style: DundaTypography.labelSm(
                    color: DundaColors.secondary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        if (visibleItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.queue_rounded,
                  color: DundaColors.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Select a station from Radio to populate the live queue.',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < visibleItems.length; i++) ...[
                  InkWell(
                    onTap: () => _radioAudio.play(visibleItems[i], queue),
                    child: Container(
                      color: visibleItems[i].id == _activeStation.id
                          ? DundaColors.primaryContainer.withValues(alpha: 0.20)
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            visibleItems[i].id == _activeStation.id
                                ? Icons.graphic_eq_rounded
                                : Icons.radio_rounded,
                            color: visibleItems[i].id == _activeStation.id
                                ? DundaColors.secondary
                                : DundaColors.onSurfaceVariant,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visibleItems[i].name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: visibleItems[i].id ==
                                            _activeStation.id
                                        ? DundaColors.secondary
                                        : DundaColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  visibleItems[i].subtitle,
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
                          if (visibleItems[i].id == _activeStation.id)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: DundaColors.primaryContainer,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                'NOW',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.secondary,
                                  fontWeight: FontWeight.w800,
                                ).copyWith(fontSize: 9),
                              ),
                            )
                          else
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: DundaColors.onSurfaceVariant,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (i < visibleItems.length - 1)
                    Divider(
                      height: 1,
                      indent: 46,
                      endIndent: 14,
                      color: DundaColors.surfaceDim.withValues(alpha: 0.9),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: DundaTypography.headlineMd(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FREQUENCY',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _activeStation.frequency,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FORMAT',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _activeStation.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: DundaColors.surfaceDim.withValues(alpha: 0.9),
              ),
              const SizedBox(height: 12),
              Text(
                '${_activeStation.name} streams ${_activeStation.category.toLowerCase()} programming live on Dunda Radio.',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
