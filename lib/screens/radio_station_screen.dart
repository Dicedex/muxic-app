import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/radio_api_service.dart';
import '../widgets/dunda_motion.dart';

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
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrqwgOmT5DXzErHFXIBiMFffnJGMwVeEsY03ansOhyY0r3eFNZBwwIPuwaEUY3mFAO5MqaAEPUF-nVpi6kZ9m5G0mImOJvouKK_wO7_MRCy2RB2kDMI12PWLt8xKQR7UDPvK4sWg1K_Cw39BmLYmwHOsQBDXLP-OsYOiqpiV7AN-MDrKSR3Yp-iIS8e8d_bSNyNDssgBcGYCpMeV4lk9GTY26k7418vlTDUMegk5r6hUGSbe6PvNm3chliJThPl0lxu9e5rrewnQ';

  @override
  State<DundaRadioStationScreen> createState() =>
      _DundaRadioStationScreenState();
}

class _DundaRadioStationScreenState extends State<DundaRadioStationScreen>
    with SingleTickerProviderStateMixin {
  final RadioAudioController _radioAudio = RadioAudioController.instance;
  final RadioFavoritesController _radioFavorites =
      RadioFavoritesController.instance;
  final RadioApiService _radioApi = const RadioApiService();
  late final AnimationController _waveController;
  bool _isMuted = false;
  bool _showAllQueue = false;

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
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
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

  bool get _isPlaying => _radioAudio.state.isPlaying;

  void _onAudioOrFavChanged() {
    if (!mounted) return;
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
    _waveController.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    _radioAudio.togglePlayPause();
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: DundaTypography.bodyMd(color: DundaColors.onSurface),
          ),
          backgroundColor: DundaColors.surfaceContainerHighest,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 76, bottom: 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 40),
                          child: _buildHeroBranding(),
                        ),
                        const SizedBox(height: 28),
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 110),
                          child: _buildLivePlayerCard(),
                        ),
                        const SizedBox(height: 32),
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 180),
                          child: _buildStationQueueSection(),
                        ),
                        const SizedBox(height: 32),
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 250),
                          child: _buildAboutSection(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopHeader(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: DundaColors.surface.withValues(alpha: 0.85),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 60,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    PressableScaleButton(
                      pressedScale: 0.94,
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacementNamed('/radio');
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: DundaColors.onSurface,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _activeStation.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _resolvedHeroImageUrl {
    final url = _activeStation.imageUrl.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return DundaRadioStationScreen._defaultHeroImageUrl;
  }

  Widget _buildHeroBranding() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double heroSize = math.min(constraints.maxWidth, 400);
        return Center(
          child: SizedBox(
            width: heroSize,
            height: heroSize,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: DundaElevation.cardHigh,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _activeStation.imageUrl.trim().startsWith('assets/')
                      ? Image.asset(
                          _activeStation.imageUrl.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => DundaNetworkImage(
                            url: _resolvedHeroImageUrl,
                            fit: BoxFit.cover,
                          ),
                        )
                      : DundaNetworkImage(
                          url: _resolvedHeroImageUrl,
                          fit: BoxFit.cover,
                        ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          DundaColors.surface.withValues(alpha: 0.28),
                          DundaColors.surface,
                        ],
                        stops: const [0.35, 0.72, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.error,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            'LIVE',
                            style: DundaTypography.labelSm(
                              color: DundaColors.onError,
                              fontWeight: FontWeight.w800,
                            ).copyWith(letterSpacing: 1.4),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _activeStation.name.toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.displayLgMobile(
                            color: DundaColors.onSurface,
                          ).copyWith(
                            fontSize: 32,
                            height: 1.08,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLivePlayerCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(16),
            boxShadow: DundaElevation.cardHigh,
          ),
          child: Column(
            children: [
              Text(
                'NOW ON AIR',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 2.2),
              ),
              const SizedBox(height: 10),
              Text(
                _radioAudio.state.currentStation != null
                    ? _activeStation.subtitle
                    : widget.showTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineLg(
                  color: DundaColors.onSurface,
                ).copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _radioAudio.state.currentStation != null
                    ? _activeStation.frequency
                    : widget.hosts,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 36,
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(_wavePhases.length, (index) {
                        final double phase = _wavePhases[index];
                        final double barHeight = _isPlaying
                            ? 8 +
                                18 *
                                    (0.5 +
                                        0.5 *
                                            math.sin((_waveController.value +
                                                    phase) *
                                                2 *
                                                math.pi))
                            : 8 + (index % 3) * 3.0;
                        return Container(
                          width: 5,
                          height: barHeight,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: DundaColors.primary,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 26),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isCompact = constraints.maxWidth < 280;
                  final double playSize = isCompact ? 62 : 74;
                  final double playIconSize = isCompact ? 32 : 38;
                  final double skipIconSize = isCompact ? 24 : 28;
                  final double sideIconSize = isCompact ? 20 : 22;
                  final double iconPad = isCompact ? 4 : 8;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _radioFavorites.toggle(_activeStation),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            _radioFavorites.isFavorite(_activeStation.id)
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            color: _radioFavorites.isFavorite(_activeStation.id)
                                ? DundaColors.secondary
                                : DundaColors.onSurfaceVariant,
                            size: sideIconSize,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _radioAudio.playPrevious(),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            Icons.skip_previous_rounded,
                            color: DundaColors.onSurfaceVariant,
                            size: skipIconSize,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.94,
                        onTap: _togglePlayback,
                        child: Container(
                          width: playSize,
                          height: playSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                DundaColors.primary,
                                DundaColors.primaryContainer,
                              ],
                            ),
                            boxShadow: DundaElevation.emeraldGlow(
                              alpha: 0.28,
                              blur: 22,
                            ),
                          ),
                          child: _radioAudio.state.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(18),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: DundaColors.onPrimary,
                                  ),
                                )
                              : Icon(
                                  _isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: DundaColors.onPrimary,
                                  size: playIconSize,
                                ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _radioAudio.playNext(),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            Icons.skip_next_rounded,
                            color: DundaColors.onSurfaceVariant,
                            size: skipIconSize,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          setState(() {
                            _isMuted = !_isMuted;
                            _radioAudio.setVolume(_isMuted ? 0.0 : 0.8);
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            _isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: _isMuted
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                            size: sideIconSize,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _radioAudio.state.isError
                    ? () {
                        final queue = _radioAudio.state.playlist.isNotEmpty
                            ? _radioAudio.state.playlist
                            : (widget.playlist ?? [_activeStation]);
                        _radioAudio.play(_activeStation, queue);
                      }
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _radioAudio.state.isError
                        ? DundaColors.errorContainer
                        : _isPlaying
                            ? DundaColors.primary.withValues(alpha: 0.08)
                            : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: DundaElevation.cardLow,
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
                                      ? DundaColors.primary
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
                        )
                      else if (_isPlaying)
                        Text(
                          'LIVE',
                          style: DundaTypography.labelSm(
                            color: DundaColors.error,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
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
                style: DundaTypography.headlineLg(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (queue.length > 4) ...[
              const SizedBox(width: 12),
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () {
                  setState(() => _showAllQueue = !_showAllQueue);
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    _showAllQueue ? 'SHOW LESS' : 'VIEW ALL (${queue.length})',
                    style: DundaTypography.labelMd(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(letterSpacing: 1.2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        if (visibleItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              boxShadow: DundaElevation.cardLow,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.queue_music_rounded,
                  color: DundaColors.onSurfaceVariant,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Select a station from Radio to populate the live queue.',
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/radio');
                  },
                  child: Text(
                    'BROWSE',
                    style: DundaTypography.labelMd(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...visibleItems.map((station) {
            final isCurrent = station.id == _activeStation.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PressableScaleButton(
                pressedScale: 0.98,
                onTap: () => _radioAudio.play(station, queue),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? DundaColors.surfaceContainerHigh
                        : DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isCurrent
                        ? DundaElevation.cardHigh
                        : DundaElevation.cardLow,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCurrent
                            ? Icons.graphic_eq_rounded
                            : Icons.radio_rounded,
                        color: isCurrent
                            ? DundaColors.primary
                            : DundaColors.onSurfaceVariant,
                        size: 22,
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
                      const SizedBox(width: 8),
                      if (isCurrent)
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
                          size: 22,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: DundaTypography.headlineLg(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            boxShadow: DundaElevation.cardLow,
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
                          ).copyWith(letterSpacing: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _activeStation.frequency,
                          style: DundaTypography.bodyLg(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FORMAT',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _activeStation.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodyLg(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(
                height: 1,
                color: DundaColors.outlineVariant.withValues(alpha: 0.35),
              ),
              const SizedBox(height: 16),
              Text(
                '${_activeStation.name} streams ${_activeStation.category.toLowerCase()} programming live on Dunda Radio.',
                style: DundaTypography.bodyMd(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildAboutIconButton(
                    icon: Icons.public_rounded,
                    onTap: () => _showFeedback('Opening station website'),
                  ),
                  const SizedBox(width: 12),
                  _buildAboutIconButton(
                    icon: Icons.alternate_email_rounded,
                    onTap: () => _showFeedback('Studio email copied'),
                  ),
                  const SizedBox(width: 12),
                  _buildAboutIconButton(
                    icon: Icons.call_rounded,
                    onTap: () => _showFeedback('Studio request line ready'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAboutIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      pressedScale: 0.92,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHighest,
          shape: BoxShape.circle,
          boxShadow: DundaElevation.cardLow,
        ),
        child: Icon(
          icon,
          color: DundaColors.onSurface,
          size: 20,
        ),
      ),
    );
  }
}
