import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/media_notification_service.dart';
import '../services/radio_http_client.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import '../widgets/library_toggle_button.dart';

class _PodcastEpisodeItem {
  final String showTitle;
  final String hostName;
  final String episodeTitle;
  final String durationLabel;
  final String imageUrl;

  const _PodcastEpisodeItem({
    required this.showTitle,
    required this.hostName,
    required this.episodeTitle,
    required this.durationLabel,
    required this.imageUrl,
  });
}

class _PodcastChapter {
  final String time;
  final String title;
  final String subtitle;
  final double progress;

  const _PodcastChapter({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.progress,
  });
}

class _TranscriptLine {
  final String speaker;
  final String time;
  final String quote;
  final int chapterIndex;
  final bool isAccent;

  const _TranscriptLine({
    required this.speaker,
    required this.time,
    required this.quote,
    required this.chapterIndex,
    this.isAccent = false,
  });
}

/// Full-screen Podcast Player redesigned to match Dunda's Spotify / Apple Music /
/// Deezer Now Playing interface, with slide-down-to-collapse, horizontal chapter
/// swiping on artwork, clean scrubber/transport controls, and a subtle full-screen
/// transcript mode.
class DundaPodcastPlayerScreen extends StatefulWidget {
  final String showTitle;
  final String hostName;
  final String episodeTitle;
  final String durationLabel;
  final String imageUrl;

  const DundaPodcastPlayerScreen({
    super.key,
    this.showTitle = 'That Zed Podcast',
    this.hostName = 'Hosted by Royce & K-Star',
    this.episodeTitle =
        'Ep. 146: Slapdee & Macky 2: The Reconciliation Era & 20 Years of Hip-Hop',
    this.durationLabel = '1h 24m',
    this.imageUrl = _defaultArtworkUrl,
  });

  static const String _defaultArtworkUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDS0qCbkk8eLoZzrNlG0xRWpZglj_20Hk09PwLDt165dNbzN7TCPhQj7Dy5MiqD6lf-R1vV2ZrXjln1TfPR6ky0YzFPXuiQSSq8uz5BLasjjW9ONnet2bOR6zs2O3jxiVHCiqphIIcaNpRJBFQ6aepj6SO19tDevr3VgMxCEL9aA_cBzh2wmTAD7Gq5S8NlYGMAVVZZ4u4Ktxjv0svmMBthSinUF97Uz_wyo92b6Xw';

  /// Slide-up / slide-down route matching Now Playing.
  static Route<void> buildRoute({
    String showTitle = 'That Zed Podcast',
    String hostName = 'Hosted by Royce & K-Star',
    String episodeTitle =
        'Ep. 146: Slapdee & Macky 2: The Reconciliation Era & 20 Years of Hip-Hop',
    String durationLabel = '1h 24m',
    String imageUrl = _defaultArtworkUrl,
  }) {
    return PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => DundaPodcastPlayerScreen(
        showTitle: showTitle,
        hostName: hostName,
        episodeTitle: episodeTitle,
        durationLabel: durationLabel,
        imageUrl: imageUrl,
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
  State<DundaPodcastPlayerScreen> createState() =>
      _DundaPodcastPlayerScreenState();
}

class _DundaPodcastPlayerScreenState extends State<DundaPodcastPlayerScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _speeds = ['1.0x', '1.2x', '1.5x', '2.0x'];
  static const List<String> _sleepTimers = ['Off', '15m', '30m', '45m', '60m'];

  static const List<_PodcastChapter> _chapters = [
    _PodcastChapter(
      time: '00:00',
      title: 'Ch 1: Intro & Street Check-in',
      subtitle: 'Opening banter & studio warmup',
      progress: 0.12,
    ),
    _PodcastChapter(
      time: '08:45',
      title: 'Ch 2: The Early Sound & Cassette Era',
      subtitle: 'DIY production and underground tapes',
      progress: 0.34,
    ),
    _PodcastChapter(
      time: '21:10',
      title: 'Ch 3: The Reconciliation Era',
      subtitle: 'The clash that redefined regional hip hop',
      progress: 0.56,
    ),
    _PodcastChapter(
      time: '44:30',
      title: 'Ch 4: Secret Studio Sessions',
      subtitle: 'Unreleased tracks unearthed from 2016',
      progress: 0.78,
    ),
    _PodcastChapter(
      time: '1:02:15',
      title: 'Ch 5: Joint Stadium Tour Vision',
      subtitle: 'Looking ahead to live arena dates',
      progress: 0.92,
    ),
  ];

  static const List<_TranscriptLine> _transcript = [
    _TranscriptLine(
      speaker: 'Royce (Host)',
      time: '23:45',
      quote:
          '“When you two were trading verses back in 2012, did you ever imagine sharing a stadium stage?”',
      chapterIndex: 1,
    ),
    _TranscriptLine(
      speaker: 'Macky 2',
      time: '24:02',
      quote:
          '“The energy was pure hunger. We weren’t fighting each other, we were fighting for the music to be respected everywhere.”',
      chapterIndex: 2,
      isAccent: true,
    ),
    _TranscriptLine(
      speaker: 'Slapdee',
      time: '24:18',
      quote:
          '“Studio microphones met raw street energy. When we merged those two worlds, the movement became unstoppable.”',
      chapterIndex: 2,
    ),
    _TranscriptLine(
      speaker: 'K-Star (Host)',
      time: '24:40',
      quote:
          '“And now the next generation is blending both styles effortlessly across the continent…”',
      chapterIndex: 3,
    ),
  ];

  final ScrollController _scrollController = ScrollController();
  late final PageController _artworkPageController;
  late final AnimationController _snapBackController;
  late final List<_PodcastEpisodeItem> _episodes;
  Timer? _playbackTimer;

  bool _isPlaying = true;
  bool _isSaved = false;
  int _speedIndex = 1;
  int _timerIndex = 3;
  int _activeEpisodeIndex = 0;
  int _activeChapterIndex = 2;
  int _activeTranscriptIndex = 2;
  double _progress = 0.52;

  _PodcastEpisodeItem get _activeEpisode => _episodes[_activeEpisodeIndex];

  void _syncPodcastNotification() {
    if (!mounted) return;
    final ep = _activeEpisode;
    const totalMs = 84 * 60 * 1000;
    final positionMs = (_progress.clamp(0.0, 1.0) * totalMs).round();
    final speedStr = _speeds[_speedIndex].replaceAll('x', '');
    final rate = double.tryParse(speedStr) ?? 1.0;

    DundaMediaNotificationService.instance.showOrUpdate(
      DundaMediaNotificationState(
        kind: DundaMediaKind.podcast,
        id: 'podcast_$_activeEpisodeIndex',
        title: ep.episodeTitle,
        subtitle: ep.showTitle,
        collectionLabel: ep.hostName,
        artworkUrl: ep.imageUrl,
        isPlaying: _isPlaying,
        isLive: false,
        isFavorite: _isSaved,
        durationMs: totalMs,
        positionMs: positionMs,
        playbackRate: rate,
      ),
      onPlay: () {
        if (!mounted) return;
        setState(() => _isPlaying = true);
        _syncPodcastNotification();
      },
      onPause: () {
        if (!mounted) return;
        setState(() => _isPlaying = false);
        _syncPodcastNotification();
      },
      onNext: () => _selectEpisode((_activeEpisodeIndex + 1) % _episodes.length),
      onPrevious: () => _selectEpisode(
        (_activeEpisodeIndex - 1 + _episodes.length) % _episodes.length,
      ),
      onStop: () {
        if (!mounted) return;
        setState(() => _isPlaying = false);
        DundaMediaNotificationService.instance.clear();
      },
      onToggleFavorite: () {
        if (!mounted) return;
        setState(() => _isSaved = !_isSaved);
        _syncPodcastNotification();
      },
      onSeekTo: (pos) {
        if (!mounted) return;
        setState(() {
          _progress = (pos.inMilliseconds / totalMs).clamp(0.0, 1.0);
        });
        _syncPodcastNotification();
      },
    );
  }

  void _selectEpisode(int index) {
    if (index < 0 || index >= _episodes.length) return;
    if (_activeEpisodeIndex == index) return;
    setState(() {
      _activeEpisodeIndex = index;
      _activeChapterIndex = 0;
      _progress = _chapters.first.progress;
    });
    if (_artworkPageController.hasClients) {
      final page = _artworkPageController.page?.round();
      if (page != index) {
        _artworkPageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
    _syncPodcastNotification();
  }

  double _dragOffsetY = 0.0;
  double _snapStartY = 0.0;
  Offset? _pointerDownPosition;
  DateTime? _pointerDownTime;
  bool _isDraggingSheetDown = false;
  bool _isHandleDragActive = false;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _episodes = [
      _PodcastEpisodeItem(
        showTitle: widget.showTitle,
        hostName: widget.hostName,
        episodeTitle: widget.episodeTitle,
        durationLabel: widget.durationLabel,
        imageUrl: widget.imageUrl,
      ),
      const _PodcastEpisodeItem(
        showTitle: 'That Zed Podcast',
        hostName: 'Hosted by Royce & K-Star',
        episodeTitle:
            'Ep. 145: Inside Lusaka’s Night Studio Boom & Afro-Pop Mixing',
        durationLabel: '58m',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCJD-ZV6CUOFYgzV7klrNSNSRWouNtMcqSUfFAl-dmvGALDeilLJgEObjeCNBdLcVflQyMRcSq8xhNOtr1T9EBFsq7xrqLQuN2VEBL_CngkrrAtzofstvzj7RquXNeFg1tsrs9hMxQTawRVHVOYq2kbB-8Gt-kBOlPvKkiU9vwQveJ4g9maOd86Zq85MCuS9i4a-m5NKqoqGLOZMYbdA1Aqdj9bfc9ZBhmuIro-yOY',
      ),
      const _PodcastEpisodeItem(
        showTitle: 'Copperbelt Unplugged',
        hostName: 'Hosted by Chanda M.',
        episodeTitle: 'Ep. 144: Why Live Band Arrangements Are Back in 2025',
        durationLabel: '46m',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDnbdBFEHr58_ykE0A0u_Ve3le3L0Nif0h2dpg4D7HEiS2He8CI4sJmnwf7XG9jIPWV9E3B8wKEWDoeSBFSYSgwgRH3H0ZIg15Ac4C5hE2Dkk3CxdQOBfslllrdfrtYNNmf5DQ3_I8Eodjt1w5z1ZdhxmP74XQtAzZOZvzro0NiGcjejbP_PHnvL63oup8Dju83IeLl6qU_UpdwZ0AHToCLx-XpbSj3fZr9DjtDxFs',
      ),
      const _PodcastEpisodeItem(
        showTitle: 'Zed Culture Roundtable',
        hostName: 'Hosted by DJ Mzenga',
        episodeTitle: 'Ep. 143: Building Offline-First Audio Apps for Commuters',
        durationLabel: '51m',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCew6al6y-A8ahG2CF59tHnpDcBMvWmbE_5trGK1uOnyFYLwz2PnvBvtbTFNiveVNHNnMbynIgMRNMDQjK6afXKcpJbD2vfE-cTkTMzjqem4AvJeHjkxmAouzX2Zf1kSp1WR5fRDfJ3bF0RDvlDTN4w1JF0dwE-x2TWYMCNBgX6zttbcyek3_1I0Fc0Y1Wl96wEraCMbBCWxRb0C9j0X5nXGhkP80DWRF3YyGPcdO4',
      ),
    ];
    _artworkPageController = PageController(initialPage: 0);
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncPodcastNotification();
    });
    _startPlaybackTimer();
  }

  void _startPlaybackTimer() {
    _playbackTimer?.cancel();
    if (isFlutterTestEnv) return;
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isPlaying) return;
      final speedStr = _speeds[_speedIndex].replaceAll('x', '');
      final rate = double.tryParse(speedStr) ?? 1.0;
      const totalSeconds = 84 * 60;
      final step = rate / totalSeconds;
      final next = _progress + step;
      if (next >= 1.0) {
        _selectEpisode((_activeEpisodeIndex + 1) % _episodes.length);
      } else {
        setState(() => _progress = next);
        _syncPodcastNotification();
      }
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _scrollController.dispose();
    _artworkPageController.dispose();
    _snapBackController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/podcasts');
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

  String _formatTimestamp(double progress) {
    const totalMinutes = 84;
    final currentMinutes = (progress * totalMinutes).round().clamp(0, 84);
    final mins = currentMinutes.toString().padLeft(2, '0');
    return '$mins:18';
  }

  String _formatRemaining(double progress) {
    const totalMinutes = 84;
    final rem = (totalMinutes - (progress * totalMinutes).round()).clamp(0, 84);
    return '-${rem.toString().padLeft(2, '0')}:42';
  }

  void _openFullScreenTranscript() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => _FullScreenTranscriptView(
          showTitle: _activeEpisode.showTitle,
          episodeTitle: _activeEpisode.episodeTitle,
          imageUrl: _activeEpisode.imageUrl,
          lines: _transcript,
          initialActiveIndex: _activeTranscriptIndex,
          onSelectLine: (index) {
            if (!mounted) return;
            setState(() {
              _activeTranscriptIndex = index;
              _activeChapterIndex = _transcript[index].chapterIndex;
              _progress = _chapters[_transcript[index].chapterIndex].progress;
            });
          },
        ),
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final activeChapter = _chapters[_activeChapterIndex];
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
                            key: const Key('podcast_player_drag_handle'),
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

                          // Hero Episode Artwork (swipe left/right for chapter)
                          _buildArtworkHero(),
                          const SizedBox(height: 22),

                          // Left-aligned Episode Title & Show Info
                          _buildEpisodeMetadata(),
                          const SizedBox(height: 18),

                          // Clean Interactive Scrubber & Active Chapter
                          _buildScrubber(activeChapter),
                          const SizedBox(height: 14),

                          // Transport Controls (Speed, -10s, Play/Pause, +30s, Timer)
                          _buildTransportControls(),
                          const SizedBox(height: 26),

                          // Episode Chapters Strip
                          _buildChaptersSection(),
                          const SizedBox(height: 22),

                          // Spotify-Style Live Transcript Card with subtle Full-Screen option
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildTranscriptCard(),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: _dismiss,
            child: SizedBox(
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
                  'NOW PLAYING',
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
                  _activeEpisode.showTitle,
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
          LibraryToggleButton(
            isInLibrary: _isSaved,
            onToggle: () {
              final ep = _activeEpisode;
              final epId = 'podcast_ep_${_activeEpisodeIndex}_${ep.episodeTitle.hashCode}';
              setState(() => _isSaved = !_isSaved);
              DundaStateController.instance.toggleSavePodcast(
                epId,
                customItem: DundaLibraryPodcastItem(
                  id: epId,
                  title: ep.episodeTitle,
                  hostOrShow: ep.showTitle,
                  category: 'Podcast Episode',
                  durationLabel: ep.durationLabel,
                  imageUrl: ep.imageUrl,
                  isEpisode: true,
                ),
              );
              _syncPodcastNotification();
              _showFeedback(
                _isSaved
                    ? 'Saved episode to Library'
                    : 'Removed episode from Library',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkHero() {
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
                key: const Key('podcast_artwork_pageview'),
                controller: _artworkPageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _episodes.length,
                onPageChanged: _selectEpisode,
                itemBuilder: (context, index) {
                  final ep = _episodes[index];
                  final isCurrent = index == _activeEpisodeIndex;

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
                          url: ep.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: Container(
                            color: DundaColors.primaryContainer,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.podcasts_rounded,
                              size: 80,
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

  Widget _buildEpisodeMetadata() {
    final ep = _activeEpisode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ep.episodeTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${ep.hostName} • ${ep.durationLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.titleSm(
              color: DundaColors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrubber(_PodcastChapter activeChapter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    activeChapter.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.labelSm(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_activeChapterIndex + 1} / ${_chapters.length}',
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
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
              value: _progress.clamp(0.0, 1.0),
              onChanged: (v) {
                setState(() => _progress = v);
                _syncPodcastNotification();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTimestamp(_progress),
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _formatRemaining(_progress),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PressableScaleButton(
            pressedScale: 0.92,
            onTap: () {
              setState(() => _speedIndex = (_speedIndex + 1) % _speeds.length);
              _syncPodcastNotification();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                _speeds[_speedIndex],
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              setState(() => _progress = (_progress - 0.06).clamp(0.0, 1.0));
              _syncPodcastNotification();
            },
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.replay_10_rounded,
                size: 32,
                color: DundaColors.onSurface,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.93,
            onTap: () {
              setState(() => _isPlaying = !_isPlaying);
              _syncPodcastNotification();
            },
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
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 38,
                color: DundaColors.onPrimary,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.90,
            onTap: () {
              setState(() => _progress = (_progress + 0.08).clamp(0.0, 1.0));
              _syncPodcastNotification();
            },
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.forward_30_rounded,
                size: 32,
                color: DundaColors.onSurface,
              ),
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.92,
            onTap: () => setState(
              () => _timerIndex = (_timerIndex + 1) % _sleepTimers.length,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bedtime_rounded,
                    size: 13,
                    color: DundaColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _sleepTimers[_timerIndex],
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Episode Chapters',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: _chapters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final ch = _chapters[index];
              final isCurrent = index == _activeChapterIndex;
              return PressableScaleButton(
                pressedScale: 0.97,
                onTap: () {
                  setState(() {
                    _activeChapterIndex = index;
                    _progress = ch.progress;
                  });
                },
                child: Container(
                  width: 224,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? DundaColors.secondary
                        : DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isCurrent ? '${ch.time} • Playing' : ch.time,
                        style: DundaTypography.labelSm(
                          color: isCurrent
                              ? DundaColors.onPrimary
                              : DundaColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ch.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: isCurrent
                              ? DundaColors.onPrimary
                              : DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 13.5),
                      ),
                      Text(
                        ch.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: isCurrent
                              ? DundaColors.onPrimary.withValues(alpha: 0.78)
                              : DundaColors.onSurfaceVariant,
                        ).copyWith(fontSize: 11),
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

  Widget _buildTranscriptCard() {
    final activeLine = _transcript[_activeTranscriptIndex];

    return GestureDetector(
      onTap: _openFullScreenTranscript,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF3B28CC),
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
                      Icons.subtitles_rounded,
                      size: 16,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Live Transcript',
                      style: DundaTypography.labelMd(
                        color: DundaColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Tooltip(
                  message: 'Full-screen transcript',
                  child: PressableScaleButton(
                    pressedScale: 0.90,
                    onTap: _openFullScreenTranscript,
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
            const SizedBox(height: 14),
            Text(
              '${activeLine.speaker} • ${activeLine.time}',
              style: DundaTypography.labelSm(
                color: DundaColors.primary.withValues(alpha: 0.90),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              activeLine.quote,
              style: DundaTypography.headlineLg(
                color: Colors.white,
              ).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullScreenTranscriptView extends StatefulWidget {
  final String showTitle;
  final String episodeTitle;
  final String imageUrl;
  final List<_TranscriptLine> lines;
  final int initialActiveIndex;
  final ValueChanged<int> onSelectLine;

  const _FullScreenTranscriptView({
    required this.showTitle,
    required this.episodeTitle,
    required this.imageUrl,
    required this.lines,
    required this.initialActiveIndex,
    required this.onSelectLine,
  });

  @override
  State<_FullScreenTranscriptView> createState() =>
      _FullScreenTranscriptViewState();
}

class _FullScreenTranscriptViewState extends State<_FullScreenTranscriptView> {
  late int _activeIndex;

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.initialActiveIndex;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF23158D),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3B28CC),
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
                            url: widget.imageUrl,
                            fit: BoxFit.cover,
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
                              widget.showTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.titleSm(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              widget.episodeTitle,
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
                      PressableScaleButton(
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
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(24, 20, 24, bottomPadding + 32),
                    itemCount: widget.lines.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 22),
                    itemBuilder: (context, index) {
                      final line = widget.lines[index];
                      final isActive = index == _activeIndex;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => _activeIndex = index);
                          widget.onSelectLine(index);
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${line.speaker} • ${line.time}',
                              style: DundaTypography.labelSm(
                                color: isActive
                                    ? DundaColors.primary
                                    : Colors.white.withValues(alpha: 0.52),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              line.quote,
                              style: DundaTypography.headlineLg(
                                color: isActive
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.56),
                              ).copyWith(
                                fontSize: isActive ? 22 : 18,
                                fontWeight:
                                    isActive ? FontWeight.w800 : FontWeight.w600,
                                height: 1.38,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
