import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';
import '../widgets/swipeable_song_row.dart';

/// Full-screen Now Playing interface inspired by Spotify, Apple Music, and Deezer,
/// styled with Dunda's Royal Indigo (#3B28CC) and Acid Yellow (#E9E900) palette.
class DundaMusicPlayerScreen extends StatefulWidget {
  const DundaMusicPlayerScreen({super.key});

  /// Slide-up / slide-down route used when expanding from the Mini-Player
  /// and collapsing back down.
  static Route<void> buildRoute() {
    return PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => const DundaMusicPlayerScreen(),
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

  /// Opens the full-screen Now Playing sheet with a bottom-up slide transition.
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(buildRoute());
  }

  @override
  State<DundaMusicPlayerScreen> createState() => _DundaMusicPlayerScreenState();
}

class _DundaMusicPlayerScreenState extends State<DundaMusicPlayerScreen>
    with SingleTickerProviderStateMixin {
  final DundaStateController _appState = DundaStateController.instance;
  final ScrollController _scrollController = ScrollController();
  late final PageController _artworkPageController;
  late final AnimationController _snapBackController;
  int _activeBottomTab = 0; // 0 = Live Lyrics, 1 = Up Next Queue

  double _dragOffsetY = 0.0;
  double _snapStartY = 0.0;
  Offset? _pointerDownPosition;
  DateTime? _pointerDownTime;
  bool _isDraggingSheetDown = false;
  bool _isHandleDragActive = false;
  bool _isDismissing = false;

  bool get _isPlaying => _appState.isPlaying;

  @override
  void initState() {
    super.initState();
    _artworkPageController = PageController(
      initialPage: _appState.currentTrackIndex,
    );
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
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    _scrollController.dispose();
    _artworkPageController.dispose();
    _snapBackController.dispose();
    super.dispose();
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
      _goBack();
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

  void _onGlobalStateChanged() {
    if (!mounted) return;
    if (_artworkPageController.hasClients) {
      final currentPage = _artworkPageController.page?.round();
      if (currentPage != null && currentPage != _appState.currentTrackIndex) {
        _artworkPageController.animateToPage(
          _appState.currentTrackIndex,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
    setState(() {});
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  void _showSnack(String message) {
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
    final track = _appState.currentTrack;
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
                          // Dedicated Grab Handle + Header Drag Zone (works at any scroll offset)
                          GestureDetector(
                            key: const Key('now_playing_drag_handle'),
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
                                // Subtle Apple Music / Spotify Top Grab Handle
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

                                // Top Navigation & Context Header
                                _buildHeaderBar(track),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Hero Square Artwork (Apple Music Scale-on-Play)
                          _buildArtworkHero(track),
                          const SizedBox(height: 24),

                          // Track Title, Artist & Producer
                          _buildTrackMetadata(track),
                          const SizedBox(height: 18),

                          // Interactive Scrubber Slider
                          _buildProgressScrubber(track),
                          const SizedBox(height: 14),

                          // Transport Controls (Shuffle, Prev, Play/Pause, Next, Repeat)
                          _buildTransportControls(),
                          const SizedBox(height: 16),

                          // Interactive Utility Row (Sleep Timer, Equalizer, Add to Playlist)
                          _buildPlayerUtilityRow(track),
                          const SizedBox(height: 20),

                          // Spotify-Style Live Lyrics Card / Interactive Up Next Queue
                          _buildLyricsOrQueueCard(track),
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

  Widget _buildHeaderBar(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _goBack,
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
                  'PLAYING FROM LIBRARY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 1.1),
                ),
                const SizedBox(height: 1),
                Text(
                  track.genreStationSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: DundaTypography.labelMd(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _NowPlayingDownloadButton(
            trackTitle: track.title,
            isAlreadyDownloaded: _appState.isSongDownloaded(track.title),
            onDownloadCompleted: () {
              if (!_appState.isSongDownloaded(track.title)) {
                _appState.toggleDownloadSong(track.title);
              }
              _showSnack('Downloaded "${track.title}" & added to Library');
            },
          ),
          LibraryToggleButton(
            isInLibrary: _appState.isCurrentTrackLiked,
            onToggle: () {
              final wasInLibrary = _appState.isCurrentTrackLiked;
              _appState.toggleLikeCurrentTrack();
              _showSnack(
                wasInLibrary
                    ? 'Removed "${track.title}" from Library'
                    : 'Added "${track.title}" to Library',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkHero(DundaTrack track) {
    const tracks = DundaStateController.catalogTracks;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final double size = math
                .min(constraints.maxWidth - 48, 340.0)
                .clamp(180.0, 340.0)
                .toDouble();

            return SizedBox(
              height: size + 24,
              child: PageView.builder(
                controller: _artworkPageController,
                physics: const BouncingScrollPhysics(),
                itemCount: tracks.length,
                onPageChanged: (index) {
                  if (index != _appState.currentTrackIndex) {
                    _appState.selectTrackByIndex(index);
                  }
                },
                itemBuilder: (context, index) {
                  final item = tracks[index];
                  final isCurrent = index == _appState.currentTrackIndex;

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
                              offset: Offset(
                                0,
                                (isCurrent && _isPlaying) ? 12 : 6,
                              ),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: DundaNetworkImage(
                          url: item.artworkUrl,
                          fit: BoxFit.cover,
                          errorWidget: Container(
                            color: DundaColors.primaryContainer,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.album_rounded,
                              size: 84,
                              color: DundaColors.secondary,
                            ),
                          ),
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

  Widget _buildTrackMetadata(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            track.title,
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
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed('/artist'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.titleSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: DundaColors.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => Navigator.of(context).pushNamed('/artist'),
            child: Text(
              track.producerCredit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.bodySm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressScrubber(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: DundaColors.secondary,
              inactiveTrackColor: DundaColors.surfaceDim,
              thumbColor: DundaColors.secondary,
              overlayColor: DundaColors.secondary.withValues(alpha: 0.14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              trackShape: const RoundedRectSliderTrackShape(),
            ),
            child: Slider(
              value: _appState.playbackProgress.clamp(0.0, 1.0),
              onChanged: _appState.seekToFraction,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _appState.formattedCurrentPosition,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  track.formattedDuration,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportControls() {
    final shuffleOn = _appState.isShuffleEnabled;
    final repeatOn = _appState.isRepeatEnabled;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Shuffle
          _buildModeIconButton(
            icon: Icons.shuffle_rounded,
            isActive: shuffleOn,
            onTap: _appState.toggleShuffle,
          ),

          // Skip Previous
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _appState.previousTrack,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  Icons.skip_previous_rounded,
                  size: 38,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Hero Play / Pause Button
          PressableScaleButton(
            pressedScale: 0.93,
            onTap: _appState.togglePlayPause,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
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
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 38,
                color: DundaColors.primary,
              ),
            ),
          ),

          // Skip Next
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _appState.nextTrack,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Icon(
                  Icons.skip_next_rounded,
                  size: 38,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ),

          // Repeat
          _buildModeIconButton(
            icon: repeatOn ? Icons.repeat_one_rounded : Icons.repeat_rounded,
            isActive: repeatOn,
            onTap: _appState.toggleRepeat,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerUtilityRow(DundaTrack track) {
    final sleepLabel = _appState.sleepTimerLabel;
    final hasTimer = sleepLabel != 'Off';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
          children: [
            _buildUtilityChip(
              chipKey: const Key('player_sleep_timer_button'),
              icon: Icons.bedtime_outlined,
              label: hasTimer ? 'Sleep • $sleepLabel' : 'Sleep Timer',
              isActive: hasTimer,
              onTap: _openSleepTimerSheet,
            ),
            const SizedBox(width: 8),
            _buildUtilityChip(
              chipKey: const Key('player_eq_button'),
              icon: Icons.tune_rounded,
              label: 'EQ • ${_appState.eqPreset}',
              isActive: _appState.busBassBoost,
              onTap: _openEqualizerSheet,
            ),
            const SizedBox(width: 8),
            _buildUtilityChip(
              chipKey: const Key('player_add_to_playlist_button'),
              icon: Icons.playlist_add_rounded,
              label: 'Add to Playlist',
              isActive: false,
              onTap: () => showAddToPlaylistSheet(
                context,
                title: track.title,
                artist: track.artist,
                albumTitle: track.genreStationSubtitle,
                duration: track.formattedDuration,
                imageUrl: track.artworkUrl,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildUtilityChip({
    required Key chipKey,
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      key: chipKey,
      pressedScale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? DundaColors.secondary
              : DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isActive
                ? DundaColors.secondary
                : DundaColors.surfaceDim,
          ),
          boxShadow: DundaElevation.cardLow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? DundaColors.primary : DundaColors.secondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: DundaTypography.labelMd(
                color: isActive ? DundaColors.primary : DundaColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSleepTimerSheet() {
    const options = ['Off', '15 min', '30 min', '45 min', 'End of Track'];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final active = _appState.sleepTimerLabel;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.72,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceDim,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Sleep Timer',
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Automatically pause playback after your chosen window.',
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final opt in options)
                  ListTile(
                    key: Key('sleep_option_${opt.replaceAll(' ', '_')}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      opt == 'Off'
                          ? Icons.timer_off_outlined
                          : Icons.bedtime_rounded,
                      color: active == opt
                          ? DundaColors.secondary
                          : DundaColors.onSurfaceVariant,
                    ),
                    title: Text(
                      opt,
                      style: DundaTypography.titleSm(
                        color: active == opt
                            ? DundaColors.secondary
                            : DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: active == opt
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: DundaColors.secondary,
                          )
                        : null,
                    onTap: () {
                      _appState.setSleepTimer(opt);
                      Navigator.of(sheetCtx).pop();
                      showDundaToast(
                        context,
                        opt == 'Off'
                            ? 'Sleep timer turned off'
                            : 'Sleep timer set for $opt',
                      );
                    },
                  ),
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  void _openEqualizerSheet() {
    const presets = ['Acoustic', 'Zed Bass', 'Vocal Clarity', 'Late Night'];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DundaColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            final currentEq = _appState.eqPreset;
            final bassOn = _appState.busBassBoost;
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceDim,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Equalizer & Audio Output',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Output: Phone Speaker • ${_appState.playerQualityBadge} Hi-Fi',
                      style: DundaTypography.bodySm(
                        color: DundaColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in presets)
                          ChoiceChip(
                            key: Key('eq_preset_${preset.replaceAll(' ', '_')}'),
                            label: Text(preset),
                            selected: currentEq == preset,
                            selectedColor: DundaColors.secondary,
                            labelStyle: DundaTypography.labelMd(
                              color: currentEq == preset
                                  ? DundaColors.primary
                                  : DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) {
                              _appState.setEqPreset(preset);
                              setModalState(() {});
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Bus & Speaker Bass Boost',
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'Enhances vocals and sub-bass outdoors',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                      value: bassOn,
                      activeThumbColor: DundaColors.secondary,
                      activeTrackColor: DundaColors.primaryContainer,
                      onChanged: (_) {
                        _appState.toggleBusBassBoost();
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModeIconButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return PressableScaleButton(
      pressedScale: 0.90,
      onTap: onTap,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive
                  ? DundaColors.secondary
                  : DundaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 3),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: isActive ? 1.0 : 0.0,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: DundaColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLyricsOrQueueCard(DundaTrack track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Clean Segmented Switcher (Live Lyrics / Up Next)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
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
                Expanded(
                  child: PressableScaleButton(
                    pressedScale: 0.98,
                    onTap: () => setState(() => _activeBottomTab = 0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeBottomTab == 0
                            ? DundaColors.secondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Live Lyrics',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: _activeBottomTab == 0
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PressableScaleButton(
                    pressedScale: 0.98,
                    onTap: () => setState(() => _activeBottomTab = 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeBottomTab == 1
                            ? DundaColors.secondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Up Next (${DundaStateController.catalogTracks.length + _appState.queuedSongTitles.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: _activeBottomTab == 1
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_activeBottomTab == 0)
            _buildSpotifyStyleLyricsCard(track)
          else
            _buildUpNextQueueCard(track),
        ],
      ),
    );
  }

  void _openFullScreenLyrics() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => const _FullScreenLyricsView(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpotifyStyleLyricsCard(DundaTrack track) {
    final lines = _syncedLyricsForTrack(track);
    final activeIndex = ((_appState.playbackProgress * lines.length).floor())
        .clamp(0, lines.length - 1);
    final prevLine = activeIndex > 0 ? lines[activeIndex - 1] : null;
    final currentLine = lines[activeIndex];
    final nextLine =
        activeIndex + 1 < lines.length ? lines[activeIndex + 1] : null;

    return GestureDetector(
      onTap: _openFullScreenLyrics,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              DundaColors.secondary,
              Color(0xFF251694),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: DundaColors.secondary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mic_rounded,
                      size: 16,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'SYNCED LYRICS',
                      style: DundaTypography.labelSm(
                        color: DundaColors.primary,
                        fontWeight: FontWeight.w800,
                      ).copyWith(letterSpacing: 1.2),
                    ),
                  ],
                ),
                Tooltip(
                  message: 'Full-screen lyrics',
                  child: PressableScaleButton(
                    pressedScale: 0.90,
                    onTap: _openFullScreenLyrics,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.open_in_full_rounded,
                        size: 15,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (prevLine != null) ...[
              Text(
                prevLine,
                style: DundaTypography.titleSm(
                  color: Colors.white.withValues(alpha: 0.50),
                  fontWeight: FontWeight.w600,
                ).copyWith(height: 1.45),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              currentLine,
              style: DundaTypography.headlineLg(
                color: Colors.white,
              ).copyWith(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.32,
              ),
            ),
            if (nextLine != null) ...[
              const SizedBox(height: 10),
              Text(
                nextLine,
                style: DundaTypography.titleSm(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontWeight: FontWeight.w600,
                ).copyWith(height: 1.45),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              '${track.artist} • Verse 2',
              style: DundaTypography.bodySm(
                color: DundaColors.primary.withValues(alpha: 0.90),
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpNextQueueCard(DundaTrack current) {
    const tracks = DundaStateController.catalogTracks;
    final userQueue = _appState.queuedSongTitles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (userQueue.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: DundaColors.surfaceDim.withValues(alpha: 0.7),
              ),
              boxShadow: DundaElevation.cardLow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Up Next Queue (${userQueue.length})',
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      GestureDetector(
                        onTap: _appState.clearUserQueue,
                        child: Text(
                          'Clear',
                          style: DundaTypography.labelMd(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: DundaColors.surfaceDim.withValues(alpha: 0.8),
                ),
                for (int i = 0; i < userQueue.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.queue_music_rounded,
                            size: 18,
                            color: DundaColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            userQueue[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          key: Key('queue_move_up_$i'),
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          onPressed: i > 0
                              ? () => _appState.moveQueueItem(i, i - 1)
                              : null,
                          icon: Icon(
                            Icons.arrow_upward_rounded,
                            color: i > 0
                                ? DundaColors.secondary
                                : DundaColors.onSurfaceVariant
                                    .withValues(alpha: 0.4),
                          ),
                        ),
                        IconButton(
                          key: Key('queue_remove_$i'),
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          onPressed: () => _appState.removeQueueItem(i),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: DundaColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < userQueue.length - 1)
                    Divider(
                      height: 1,
                      indent: 56,
                      endIndent: 14,
                      color: DundaColors.surfaceDim.withValues(alpha: 0.7),
                    ),
                ],
              ],
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: DundaColors.surfaceDim.withValues(alpha: 0.7),
            ),
            boxShadow: DundaElevation.cardLow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
          for (int i = 0; i < tracks.length; i++) ...[
            SwipeableSongRow(
              songKey: 'upnext_${tracks[i].id}',
              songTitle: tracks[i].title,
              child: InkWell(
                onTap: () => _appState.selectTrackById(tracks[i].id),
                child: Container(
                  color: tracks[i].id == current.id
                      ? DundaColors.primaryContainer.withValues(alpha: 0.20)
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Image.network(
                            tracks[i].artworkUrl,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tracks[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.titleSm(
                                color: tracks[i].id == current.id
                                    ? DundaColors.secondary
                                    : DundaColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              tracks[i].artist,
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
                      if (tracks[i].id == current.id)
                        const Icon(
                          Icons.graphic_eq_rounded,
                          size: 20,
                          color: DundaColors.secondary,
                        )
                      else
                        Text(
                          tracks[i].formattedDuration,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (i < tracks.length - 1)
              Divider(
                height: 1,
                indent: 70,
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
}

List<String> _syncedLyricsForTrack(DundaTrack track) {
  switch (track.id) {
    case 'fwedede':
      return const [
        'Lusaka lights glowing as the bassline drops...',
        'Cruising through the night, windows rolled down low...',
        'Every verse hits heavy, whole crew in the zone...',
        'Fwedede on repeat from Cairo Road to home...',
        'Hands up in the air when the 808s roll...',
        'Miles on the beat, turn the volume all the way...',
      ];
    case 'petticoat':
      return const [
        'Copperbelt flow, sharp bars every line...',
        'Started from the block, now the whole city shines...',
        'Tonny Breezy drums knocking through the speakers...',
        'Every single chorus got the whole crowd moving...',
        'Stay true to the craft, never fold under pressure...',
        'Zed rap anthem shaking every speaker...',
      ];
    default:
      return const [
        'Aweah, aweah — listen to the melody rise...',
        'Every step I take, your grace lights up the road...',
        'Natotela sana mukwai, wandekela nalila...',
        'Nkosa nga naba na iwe, munsungilile...',
        'Chililila chandi chimoneke kuli banono...',
        'Through the quiet nights and the brightest mornings...',
        'Hold my hand tight, we are stronger together...',
        'Aweah, aweah — sing it from the heart...',
      ];
  }
}

/// Full-screen synced lyrics view launched subtly from the Live Lyrics card.
class _FullScreenLyricsView extends StatelessWidget {
  const _FullScreenLyricsView();

  @override
  Widget build(BuildContext context) {
    final appState = DundaStateController.instance;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final track = appState.currentTrack;
        final lines = _syncedLyricsForTrack(track);
        final activeIndex = ((appState.playbackProgress * lines.length).floor())
            .clamp(0, lines.length - 1);

        return Scaffold(
          backgroundColor: DundaColors.secondary,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  DundaColors.secondary,
                  Color(0xFF23158D),
                  Color(0xFF140B57),
                ],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    // Subtle Top Bar (Artwork + Title/Artist + Minimize)
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 16, 12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: DundaNetworkImage(
                                url: track.artworkUrl,
                                fit: BoxFit.cover,
                                errorWidget: Container(
                                  color: DundaColors.primaryContainer,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.music_note_rounded,
                                    size: 20,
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
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.titleSm(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  track.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Exit full-screen lyrics',
                            child: PressableScaleButton(
                              pressedScale: 0.90,
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.close_fullscreen_rounded,
                                  size: 18,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Full Synced Lyrics
                    Expanded(
                      child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
                        itemCount: lines.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 22),
                        itemBuilder: (context, index) {
                          final isActive = index == activeIndex;
                          final isPast = index < activeIndex;

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              final fraction = (index + 0.15) / lines.length;
                              appState
                                  .seekToFraction(fraction.clamp(0.0, 0.99));
                            },
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              style: DundaTypography.headlineLg(
                                color: isActive
                                    ? Colors.white
                                    : Colors.white.withValues(
                                        alpha: isPast ? 0.38 : 0.65,
                                      ),
                              ).copyWith(
                                fontSize: isActive ? 26 : 21,
                                fontWeight: isActive
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                height: 1.35,
                              ),
                              child: Text(lines[index]),
                            ),
                          );
                        },
                      ),
                    ),

                    // Compact Docked Transport Controls
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        10,
                        20,
                        bottomPadding + 18,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF140B57).withValues(alpha: 0.0),
                            const Color(0xFF140B57).withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3.5,
                              activeTrackColor: DundaColors.primary,
                              inactiveTrackColor:
                                  Colors.white.withValues(alpha: 0.22),
                              thumbColor: DundaColors.primary,
                              overlayColor:
                                  DundaColors.primary.withValues(alpha: 0.18),
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 5.5,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 12,
                              ),
                            ),
                            child: Slider(
                              value: appState.playbackProgress.clamp(0.0, 1.0),
                              onChanged: appState.seekToFraction,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  appState.formattedCurrentPosition,
                                  style: DundaTypography.labelSm(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  track.formattedDuration,
                                  style: DundaTypography.labelSm(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PressableScaleButton(
                                pressedScale: 0.90,
                                onTap: appState.previousTrack,
                                child: const SizedBox(
                                  width: 46,
                                  height: 46,
                                  child: Icon(
                                    Icons.skip_previous_rounded,
                                    size: 32,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              PressableScaleButton(
                                pressedScale: 0.93,
                                onTap: appState.togglePlayPause,
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: const BoxDecoration(
                                    color: DundaColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    appState.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 32,
                                    color: DundaColors.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              PressableScaleButton(
                                pressedScale: 0.90,
                                onTap: appState.nextTrack,
                                child: const SizedBox(
                                  width: 46,
                                  height: 46,
                                  child: Icon(
                                    Icons.skip_next_rounded,
                                    size: 32,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Interactive download button for the Now Playing popup header.
/// Sweeps a circular progress ring cleanly around the icon while downloading,
/// fills to 100% upon completion, and disappears once downloaded.
class _NowPlayingDownloadButton extends StatefulWidget {
  final String trackTitle;
  final bool isAlreadyDownloaded;
  final VoidCallback onDownloadCompleted;

  const _NowPlayingDownloadButton({
    required this.trackTitle,
    required this.isAlreadyDownloaded,
    required this.onDownloadCompleted,
  });

  @override
  State<_NowPlayingDownloadButton> createState() =>
      _NowPlayingDownloadButtonState();
}

class _NowPlayingDownloadButtonState extends State<_NowPlayingDownloadButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  bool _isDownloading = false;
  bool _showCompletedFullRing = false;
  bool _dismissedAfterComplete = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )
      ..addListener(() {
        if (mounted) setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _handleCompleted();
        }
      });
  }

  @override
  void didUpdateWidget(covariant _NowPlayingDownloadButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackTitle != widget.trackTitle) {
      _progressController.reset();
      _isDownloading = false;
      _showCompletedFullRing = false;
      _dismissedAfterComplete = false;
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _startDownload() {
    if (_isDownloading || _showCompletedFullRing || widget.isAlreadyDownloaded) {
      return;
    }
    setState(() {
      _isDownloading = true;
      _showCompletedFullRing = false;
      _dismissedAfterComplete = false;
    });
    _progressController.forward(from: 0.0);
  }

  Future<void> _handleCompleted() async {
    setState(() {
      _isDownloading = false;
      _showCompletedFullRing = true;
    });
    widget.onDownloadCompleted();
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    setState(() {
      _showCompletedFullRing = false;
      _dismissedAfterComplete = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hidden = (widget.isAlreadyDownloaded &&
            !_isDownloading &&
            !_showCompletedFullRing) ||
        _dismissedAfterComplete;
    if (hidden) {
      return const SizedBox.shrink();
    }

    final double ringValue = _showCompletedFullRing
        ? 1.0
        : (_isDownloading ? _progressController.value : 0.0);

    return Tooltip(
      message: _showCompletedFullRing
          ? 'Download complete'
          : _isDownloading
              ? 'Downloading offline...'
              : 'Download for offline listening',
      child: PressableScaleButton(
        key: const Key('now_playing_download_button'),
        pressedScale: 0.88,
        onTap: _startDownload,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_isDownloading || _showCompletedFullRing)
                SizedBox(
                  key: const Key('now_playing_download_progress'),
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    value: ringValue,
                    strokeWidth: 2.6,
                    backgroundColor: DundaColors.surfaceDim,
                    color: DundaColors.secondary,
                  ),
                ),
              Icon(
                _showCompletedFullRing
                    ? Icons.check_rounded
                    : _isDownloading
                        ? Icons.arrow_downward_rounded
                        : Icons.download_for_offline_outlined,
                size: (_isDownloading || _showCompletedFullRing) ? 16 : 22,
                color: (_isDownloading || _showCompletedFullRing)
                    ? DundaColors.secondary
                    : DundaColors.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
