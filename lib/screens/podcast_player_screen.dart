import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/dunda_motion.dart';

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

  @override
  State<DundaPodcastPlayerScreen> createState() =>
      _DundaPodcastPlayerScreenState();
}

class _DundaPodcastPlayerScreenState extends State<DundaPodcastPlayerScreen> {
  static const List<String> _speeds = ['1.0x', '1.2x', '1.5x', '2.0x'];
  static const List<String> _sleepTimers = ['Off', '15m', '30m', '45m', '60m'];
  static const List<String> _outputs = [
    'Phone Speaker',
    'Bluetooth Audio',
    'Car Audio BT',
  ];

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
          '“Radio towers met raw street energy. When we merged those two worlds, the movement became unstoppable.”',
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

  bool _isPlaying = true;
  bool _isBookmarked = false;
  bool _autoScroll = true;
  int _speedIndex = 1;
  int _timerIndex = 3;
  int _outputIndex = 1;
  int _activeChapterIndex = 2;
  int _activeTranscriptIndex = 2;
  double _progress = 0.52;

  void _dismiss() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/podcasts');
    }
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

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;
    final activeChapter = _chapters[_activeChapterIndex];

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              0,
              topPadding + 72,
              0,
              bottomPadding + 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildQualityBanner(),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildOutputAndQuickActions(),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildArtworkAndMetadata(),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSegmentedScrubber(activeChapter),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildPlaybackConsole(),
                ),
                const SizedBox(height: 28),
                _buildChaptersSection(),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildTranscriptSection(),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(topPadding),
          ),
        ],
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
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _dismiss,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: DundaColors.onSurface,
                      size: 28,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'NOW PLAYING',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                          ).copyWith(letterSpacing: 1.4, fontSize: 9.5),
                        ),
                        Text(
                          widget.showTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _outputIndex = (_outputIndex + 1) % _outputs.length;
                      });
                      _showFeedback('Audio output: ${_outputs[_outputIndex]}');
                    },
                    icon: const Icon(
                      Icons.cast_rounded,
                      color: DundaColors.onSurfaceVariant,
                      size: 21,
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

  Widget _buildQualityBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(9999),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: DundaColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'LOW-DATA STREAMING',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurface,
                  fontWeight: FontWeight.w800,
                ).copyWith(fontSize: 10),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 14,
                color: DundaColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '32kbps AAC+ (22 MB)',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ).copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutputAndQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PressableScaleButton(
          pressedScale: 0.96,
          onTap: () {
            setState(() {
              _outputIndex = (_outputIndex + 1) % _outputs.length;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: DundaElevation.cardLow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bluetooth_audio_rounded,
                  size: 16,
                  color: DundaColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  _outputs[_outputIndex],
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.expand_more_rounded,
                  size: 15,
                  color: DundaColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            PressableScaleButton(
              pressedScale: 0.92,
              onTap: () {
                setState(() => _isBookmarked = !_isBookmarked);
                _showFeedback(
                  _isBookmarked ? 'Moment bookmarked' : 'Bookmark removed',
                );
              },
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  shape: BoxShape.circle,
                  boxShadow: DundaElevation.cardLow,
                ),
                child: Icon(
                  _isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  size: 17,
                  color: _isBookmarked
                      ? DundaColors.primary
                      : DundaColors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PressableScaleButton(
              pressedScale: 0.92,
              onTap: () => _showFeedback('Episode link copied'),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  shape: BoxShape.circle,
                  boxShadow: DundaElevation.cardLow,
                ),
                child: const Icon(
                  Icons.share_rounded,
                  size: 17,
                  color: DundaColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildArtworkAndMetadata() {
    return Column(
      children: [
        Container(
          width: 224,
          height: 224,
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            boxShadow: DundaElevation.cardHigh,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DundaNetworkImage(
                url: widget.imageUrl,
                fit: BoxFit.cover,
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: DundaElevation.cardLow,
                  ),
                  child: Text(
                    'DUNDA ORIGINAL',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: 9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${widget.showTitle} • ${widget.hostName}',
          textAlign: TextAlign.center,
          style: DundaTypography.bodySm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.episodeTitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: DundaTypography.headlineMd(
            color: DundaColors.onSurface,
          ).copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            _guestPill('Slapdee (XYZ)', DundaColors.primary),
            _guestPill('Macky 2 (Kopala)', DundaColors.secondary),
          ],
        ),
      ],
    );
  }

  Widget _guestPill(String name, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(9999),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mic_external_on_rounded, size: 13, color: iconColor),
          const SizedBox(width: 5),
          Text(
            name,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedScrubber(_PodcastChapter activeChapter) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: DundaElevation.cardLow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bookmark_rounded,
                      size: 14,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        activeChapter.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_activeChapterIndex + 1} of ${_chapters.length}',
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_chapters.length, (i) {
            final isDone = i < _activeChapterIndex;
            final isCurrent = i == _activeChapterIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _activeChapterIndex = i;
                    _progress = _chapters[i].progress;
                  });
                },
                child: Container(
                  height: 8,
                  margin: EdgeInsets.only(right: i < _chapters.length - 1 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: isDone
                        ? DundaColors.primary
                        : isCurrent
                            ? DundaColors.primaryContainer
                            : DundaColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatTimestamp(_progress),
              style: DundaTypography.labelSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              _formatRemaining(_progress),
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
            Text(
              widget.durationLabel,
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlaybackConsole() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: DundaElevation.cardHigh,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PressableScaleButton(
            pressedScale: 0.94,
            onTap: () {
              setState(() => _speedIndex = (_speedIndex + 1) % _speeds.length);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: DundaElevation.cardLow,
              ),
              child: Text(
                _speeds[_speedIndex],
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => _progress = (_progress - 0.06).clamp(0.0, 1.0));
            },
            icon: const Icon(
              Icons.replay_10_rounded,
              color: DundaColors.onSurface,
              size: 28,
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.92,
            onTap: () => setState(() => _isPlaying = !_isPlaying),
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                shape: BoxShape.circle,
                boxShadow: DundaElevation.cardHigh,
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: DundaColors.onPrimaryContainer,
                size: 34,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => _progress = (_progress + 0.08).clamp(0.0, 1.0));
            },
            icon: const Icon(
              Icons.forward_30_rounded,
              color: DundaColors.onSurface,
              size: 28,
            ),
          ),
          PressableScaleButton(
            pressedScale: 0.94,
            onTap: () {
              setState(() {
                _timerIndex = (_timerIndex + 1) % _sleepTimers.length;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: DundaElevation.cardLow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bedtime_rounded,
                    size: 13,
                    color: DundaColors.onSurfaceVariant,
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
          child: Row(
            children: [
              const Icon(
                Icons.segment_rounded,
                size: 18,
                color: DundaColors.onSurface,
              ),
              const SizedBox(width: 8),
              Text(
                'Episode Chapters',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            itemCount: _chapters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final ch = _chapters[index];
              final isCurrent = index == _activeChapterIndex;
              final isDone = index < _activeChapterIndex;
              return PressableScaleButton(
                pressedScale: 0.97,
                onTap: () {
                  setState(() {
                    _activeChapterIndex = index;
                    _progress = ch.progress;
                  });
                },
                child: Container(
                  width: 236,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? DundaColors.surfaceContainerHighest
                        : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isCurrent
                        ? DundaElevation.cardHigh
                        : DundaElevation.cardLow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isCurrent ? '${ch.time} • Playing' : ch.time,
                            style: DundaTypography.labelSm(
                              color: isCurrent
                                  ? DundaColors.primary
                                  : DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : isCurrent
                                    ? Icons.volume_up_rounded
                                    : Icons.schedule_rounded,
                            size: 16,
                            color: isDone || isCurrent
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      Text(
                        ch.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 13.5),
                      ),
                      Text(
                        ch.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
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

  Widget _buildTranscriptSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.subtitles_rounded,
                    size: 19,
                    color: DundaColors.onSurface,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Live Transcript',
                    style: DundaTypography.headlineMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              PressableScaleButton(
                pressedScale: 0.95,
                onTap: () => setState(() => _autoScroll = !_autoScroll),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _autoScroll
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Auto',
                        style: DundaTypography.labelSm(
                          color: _autoScroll
                              ? DundaColors.onSurface
                              : DundaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(_transcript.length, (i) {
            final line = _transcript[i];
            final isActive = i == _activeTranscriptIndex;
            return Padding(
              padding: EdgeInsets.only(bottom: i < _transcript.length - 1 ? 10 : 0),
              child: PressableScaleButton(
                pressedScale: 0.98,
                onTap: () {
                  setState(() {
                    _activeTranscriptIndex = i;
                    _activeChapterIndex = line.chapterIndex;
                    _progress = _chapters[line.chapterIndex].progress;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isActive
                        ? DundaColors.surfaceContainerHighest
                        : DundaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isActive ? DundaElevation.cardLow : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            line.speaker,
                            style: DundaTypography.labelSm(
                              color: isActive
                                  ? DundaColors.primary
                                  : line.isAccent
                                      ? DundaColors.secondary
                                      : DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            isActive ? '${line.time} • ACTIVE' : line.time,
                            style: DundaTypography.labelSm(
                              color: isActive
                                  ? DundaColors.primary
                                  : DundaColors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        line.quote,
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: PressableScaleButton(
                            pressedScale: 0.95,
                            onTap: () =>
                                _showFeedback('Quote copied to share'),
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
                                  const Icon(
                                    Icons.send_rounded,
                                    size: 13,
                                    color: DundaColors.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Share Quote',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onPrimaryContainer,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
