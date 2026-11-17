import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/dunda_motion.dart';

class DundaRadioStationScreen extends StatefulWidget {
  final String stationName;
  final String frequency;
  final String showTitle;
  final String hosts;
  final String imageUrl;

  const DundaRadioStationScreen({
    super.key,
    this.stationName = 'Power FM 99.7',
    this.frequency = '99.7 MHz',
    this.showTitle = 'The Breakfast Punch',
    this.hosts = 'with DJ Fresh & Mampi',
    this.imageUrl = _defaultHeroImageUrl,
  });

  static const String _defaultHeroImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrqwgOmT5DXzErHFXIBiMFffnJGMwVeEsY03ansOhyY0r3eFNZBwwIPuwaEUY3mFAO5MqaAEPUF-nVpi6kZ9m5G0mImOJvouKK_wO7_MRCy2RB2kDMI12PWLt8xKQR7UDPvK4sWg1K_Cw39BmLYmwHOsQBDXLP-OsYOiqpiV7AN-MDrKSR3Yp-iIS8e8d_bSNyNDssgBcGYCpMeV4lk9GTY26k7418vlTDUMegk5r6hUGSbe6PvNm3chliJThPl0lxu9e5rrewnQ';

  @override
  State<DundaRadioStationScreen> createState() =>
      _DundaRadioStationScreenState();
}

class _DundaRadioStationScreenState extends State<DundaRadioStationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  bool _isPlaying = true;
  bool _isMuted = false;
  bool _showFullWeek = false;
  final Set<int> _remindedIndices = <int>{};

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

  static const List<_FmGuideEntry> _schedule = [
    _FmGuideEntry(
      time: '06:00',
      badge: 'NOW',
      title: 'The Breakfast Punch',
      host: 'DJ Fresh & Mampi',
      isLive: true,
    ),
    _FmGuideEntry(
      time: '10:00',
      badge: 'NEXT',
      title: 'Urban Vibes',
      host: 'Sanga Tembo',
      canRemind: true,
    ),
    _FmGuideEntry(
      time: '13:00',
      badge: null,
      title: 'The Midday Mix',
      host: 'Cleo Ice Queen',
      isDimmed: true,
    ),
  ];

  static const List<_FmGuideEntry> _extraSchedule = [
    _FmGuideEntry(
      time: '16:00',
      badge: null,
      title: 'Drive Time Takeover',
      host: 'DJ Cosmo',
      canRemind: true,
    ),
    _FmGuideEntry(
      time: '20:00',
      badge: null,
      title: 'Late Night Sessions',
      host: 'Killa Beats',
      isDimmed: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _waveController.repeat();
      } else {
        _waveController.stop();
      }
    });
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
    final bool isPowerDefault =
        widget.stationName.toLowerCase().contains('power fm');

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
                          child: _buildHeroBranding(isPowerDefault),
                        ),
                        const SizedBox(height: 28),
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 110),
                          child: _buildLivePlayerCard(),
                        ),
                        const SizedBox(height: 32),
                        DundaStaggeredEntrance(
                          delay: const Duration(milliseconds: 180),
                          child: _buildFmGuideSection(),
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
                          color: DundaColors.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.stationName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.primary,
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

  Widget _buildHeroBranding(bool isPowerDefault) {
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
                  DundaNetworkImage(
                    url: widget.imageUrl,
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
                        if (isPowerDefault)
                          RichText(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'POWER FM ',
                                  style: DundaTypography.displayLgMobile(
                                    color: DundaColors.onSurface,
                                  ).copyWith(
                                    fontSize: 34,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                TextSpan(
                                  text: '99.7',
                                  style: DundaTypography.displayLgMobile(
                                    color: DundaColors.primary,
                                  ).copyWith(
                                    fontSize: 34,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.0,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            widget.stationName.toUpperCase(),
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
            border: Border.all(
              color: DundaColors.outlineVariant.withValues(alpha: 0.28),
            ),
            boxShadow: DundaElevation.emeraldGlow(alpha: 0.08, blur: 32),
          ),
          child: Column(
            children: [
              Text(
                'NOW ON AIR',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 2.2),
              ),
              const SizedBox(height: 10),
              Text(
                widget.showTitle,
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
                widget.hosts,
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
                        onTap: () => _showFeedback(
                          'Shared ${widget.stationName} (${widget.frequency})',
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            Icons.share_rounded,
                            color: DundaColors.onSurfaceVariant,
                            size: sideIconSize,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () => _showFeedback('Rewound 10 seconds'),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            Icons.replay_10_rounded,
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
                          child: Icon(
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
                        onTap: () => _showFeedback('Skipped forward 10 seconds'),
                        child: Padding(
                          padding: EdgeInsets.all(iconPad),
                          child: Icon(
                            Icons.forward_10_rounded,
                            color: DundaColors.onSurfaceVariant,
                            size: skipIconSize,
                          ),
                        ),
                      ),
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          setState(() => _isMuted = !_isMuted);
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFmGuideSection() {
    final List<_FmGuideEntry> visibleItems =
        _showFullWeek ? [..._schedule, ..._extraSchedule] : _schedule;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'FM Guide',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineLg(
                  color: DundaColors.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            PressableScaleButton(
              pressedScale: 0.95,
              onTap: () {
                setState(() => _showFullWeek = !_showFullWeek);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  _showFullWeek ? 'TODAY' : 'FULL WEEK',
                  style: DundaTypography.labelMd(
                    color: DundaColors.primary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(letterSpacing: 1.2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(visibleItems.length, (index) {
          final _FmGuideEntry item = visibleItems[index];
          final bool isReminded = _remindedIndices.contains(index);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Opacity(
              opacity: item.isDimmed ? 0.65 : 1.0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: item.isLive
                      ? DundaColors.surfaceContainerLow
                      : DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: item.isLive
                      ? const Border(
                          left: BorderSide(
                            color: DundaColors.primary,
                            width: 4,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Column(
                        children: [
                          Text(
                            item.time,
                            style: DundaTypography.bodyMd(
                              color: item.isLive
                                  ? DundaColors.primary
                                  : DundaColors.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (item.badge != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.badge!,
                              style: DundaTypography.labelSm(
                                color: item.isLive
                                    ? DundaColors.onSurfaceVariant
                                    : DundaColors.outline,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodyLg(
                              color: item.isLive
                                  ? DundaColors.onSurface
                                  : DundaColors.onSurface.withValues(alpha: 0.85),
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.host,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodyMd(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.canRemind)
                      PressableScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          setState(() {
                            if (isReminded) {
                              _remindedIndices.remove(index);
                            } else {
                              _remindedIndices.add(index);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isReminded
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded,
                            color: isReminded
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant,
                            size: 22,
                          ),
                        ),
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
                            color: DundaColors.primary,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.frequency,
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
                            color: DundaColors.primary,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Urban Hits & Talk',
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
                '${widget.stationName} is a premier urban radio station bringing you the latest in hit music, news, and talk, delivering high-energy broadcasting and live studio sessions around the clock.',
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
        decoration: const BoxDecoration(
          color: DundaColors.surfaceContainerHighest,
          shape: BoxShape.circle,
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

class _FmGuideEntry {
  final String time;
  final String? badge;
  final String title;
  final String host;
  final bool isLive;
  final bool isDimmed;
  final bool canRemind;

  const _FmGuideEntry({
    required this.time,
    this.badge,
    required this.title,
    required this.host,
    this.isLive = false,
    this.isDimmed = false,
    this.canRemind = false,
  });
}
