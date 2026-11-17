import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';
import 'radio_station_screen.dart';

class DundaRadioScreen extends StatefulWidget {
  const DundaRadioScreen({super.key});

  @override
  State<DundaRadioScreen> createState() => _DundaRadioScreenState();
}

class _DundaRadioScreenState extends State<DundaRadioScreen>
    with SingleTickerProviderStateMixin {
  final DundaStateController _appState = DundaStateController.instance;
  late final AnimationController _pulseController;

  String _activeStationName = 'Midnight Jazz FM';
  String _activeStationFreq = '104.2 MHz';
  String _activeStationImage = _heroStationImageUrl;
  bool _isMiniPlayerVisible = true;
  bool _isMiniPlaying = true;
  bool _isMiniFavorited = false;
  bool _isInMyList = false;

  static const String _heroStationImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDnUTy8a1twUIcMTIzn06rGH0ZZnm5hxQroB7_wMs49uDsq8oQ6bLGRPmJu5vNscsmjatg-N3Jp_SFOihe_O0kt4FwaBoBHLlNM-YtJt-Taa-v8Bbc8qClZhKNZO4Whvtbu_T8VlOl_7r32TGgXY25tuOMU8CHzJWr8ZhlKVznniqInoWWP2kP668CqCLcAf0zOsXB7rL8MecpmlqMwhEV5dvpDMd1j6ipikXu_YtF1VHQZjbKxmrGCuY1MMLhNLfXJGgztp0_NLQ';

  static const String _miniPlayerImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAMLkIbMbtWdpyz3SBJN-o8qbTgz8f2_GLJHxPTTUMYBqKLM39V9fiiMEkS2kurMJqmHQyFecoFzWFxJ3GBQbjSeO2gChWK0bX-8kvkFdDHeKboqSEWRzSTA1jgvYldpLzW3PAv5GKkfpiBKyaa9pZ9zt7H8AVQw6DkEcIZLqQc5a01sYplwNh5OApFZOzyn3rV8FWM_dLDySP9WqMXTvBUK0YUGZutQ2HgOUlDqLN7-oCcQXIXtk_dKQWhganu-npYDjR_nHZVuQ';

  static const List<_RadioStationItem> _localStations = [
    _RadioStationItem(
      name: 'Hot FM',
      frequency: '91.3 MHz',
      subtitle: 'Live Hits & Drive',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDO5lO1_FO8ZXeZziUev4JLpV8QV60sRJkMXaateAtOxZb3aLoNHM632_5JRe2KQbtAXH2y40dHOwOVOw4F2tk5eDbARb81_I3xWAeahRN_xO8RrxPeoOtb8LIMgOlFDCAfHIL4Ytf5tUx6xweYzlBh5FSh4WTZcRYUqR1Tcipgy5-a90dY_tTw9zQzsJFxi8uGH1_B3tDw1UnkQEwO5GWIbRluKEIxHclY8bkNSLYAKE-E7HvZcFL5t_LcMcW9-zsxIbvqK1oOWg',
    ),
    _RadioStationItem(
      name: 'Phoenix FM',
      frequency: '96.5 MHz',
      subtitle: 'News, Talk & Music',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDxSYcMS627KJxrDo4Huy2YaBoN-yq_eWpWb1B9BOAD8DT3kWRHkhqjiO7Gc43-5yedrJLExgJf6XMUvKotPnuYCZ-PlN4xPDS1Iz8RIZQkYyGVk_K3TUlV_BYwkcgUYpfrbmwD4TuG4J7-yeRpPGHPPrnWj9lld0XP1GvdgNgyUe0gVk7x5ghOb0vmR9TFJqohdQs_bjuk1GjOwplDMaGls2_fWTQKEndeTuBoMmcrcOU2dbM2TPNVvN_RH-ffQo4HhiZdBGVnbA',
    ),
    _RadioStationItem(
      name: 'Radio 2',
      frequency: '88.2 MHz',
      subtitle: 'Classic & Urban Mix',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDMP0OZBt0JknSni-xww4UM52J5Fd8v9zT4HVpg0sYBgOEKr6-lLyHEggjDRtRobDN1eooy3qX5RX94xlWF7Gu5pTeYKoxNeKgerXjNZld41A9y90CCnKuS5hF1mkuYXoz0db7VoD6bSJNnzhD14J4_TbNDiDz5DEXRyn7oiApjZBNqeSptXiOCJCpNI6AWtcxSOTm1MZfaxd0ml4aCBivNb94HTJYcftPboL-MC6fZXU20ky20k1Y33WYqphcqSrJB4nHl5Mpn5g',
    ),
    _RadioStationItem(
      name: 'Flava FM',
      frequency: '101.1 MHz',
      subtitle: 'Youth Beats & Vibes',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB0oz7t6aFR0hkDCXVgSxLC44FaSj7sCWFTcQk7xTnEPqBem3SB6ejdOIZ7kgm9OcOmwXfuelJjKDryz5nNoAZu9s1W3vyREcgmasvRAcX245aww3IP8g0ykRvzRBovOuK_X_h17Bjqb0h1fRrweKnukPHeGrcCzFAVGsDLkTSuWy5WLDbcmzM6Q9qcZ82buqRz2yJTvs7ZhMnv3qkl5KywaVAF--fzH4UbKAWlw4yX4U714vuwlmYVZD_SNXCLSrCA8A7EORyNDg',
    ),
  ];

  static const List<_TalkRadioItem> _talkShows = [
    _TalkRadioItem(
      title: 'Daily News',
      subtitle: 'Live: Morning Briefing with Joyce Banda',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCdnAoyfWP2GOaDtOmSmV2UT5GcBXKt9a_iaBxi16P10zH0wOkKgkocWcSei1VG0Sv7EdMXkJLK0nfuy2xEZ_pER0Fnecgwskiw65G5kRIa4fSptrnUR4p_5xvOfJN84dYSSwdWoquEU33JR4KFAnnVVb3Z6-dihmDe0y4-GemVMv-I1e9I_pBMiornDYbhac6JhakWSntvd7R_xp-nwFsO4TbQ8PdN6GsJY6oYgGLub4uIm1YD_0OiKwb8-pI-IljsG5lQQa84bw',
    ),
    _TalkRadioItem(
      title: 'The Mind Lab',
      subtitle: 'Psychology and Culture discussion',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBk1GIoOC84P1ndkgftOdGRBct7xDr_7Sk2p6E6eKSfqjTato8T5HirCoY1QZcZ2fUwOcxR8AoOx8z1jPsy7XJr2qvFv1G5A-DFTwjcKeCkpZtR5tl-zsnnQAPTJI1KI819gO7a6ol7wy0LMv4snIXm7RbkQxVNKPPCSfukN3A7KKUn8v8nUbgi3jt9Yril8m12ZN_9CDR02bBJYkdTf_l1R_uzCUXF-9JKJmP6U0lMxiQpNYgbDB0LXej7kD25Tm988JVGDrd04Q',
    ),
    _TalkRadioItem(
      title: 'Global Affairs',
      subtitle: 'World news and current events',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBiZ_DelSJ2Z_WBs5qJ_TxgnjmrjJLLzScK9ADNCMRK7jzSJR7U_FFVW_fJAZrsvvkDqr5XKEBuiTxFqZUtdhhTWBoIY6cr3Osnh7pHKfTCzXW52Uz8sSqVsdeu-FmI021zISmYu0NWk3bBSK-4zkPLFUrbph3gFidGnASZY8LjofSggfGtYPHWvri_ejwTvVIGGNJcndkuWJOG5RhINh-wy-Z3Q0DaUn7b3CRApJ2zI_DpM9Wnu4LvGiOQJEbKubtpC21OOseuBA',
    ),
  ];

  static const List<_PodcastItem> _podcasts = [
    _PodcastItem(
      title: 'Tech Pulse',
      episodes: '12 Episodes',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCwWGX6GkA6qLdcHiX-K8V8uDws21oLULEtHEtEIR-s2-HSjgN3MgGqte-p251WP1MiXchaajK33rHuQPOA9bhkcu0MBGLTU0BBUTi2aM383imaKSc3aMhJGMPXlorW5liJc-318MFopISAQKgioTMcMSPV7uRVvNHWocMTCHg1dVUmQB-uInkvxA6PWDgo8WLIptNu3VSIfFxqfNRYWKkJ7nFzF47KqSQCtA66j6m4ozRkzQqzyH0Bx2mBUiHURx_jUa5Og5A9JA',
    ),
    _PodcastItem(
      title: 'Dark Tales',
      episodes: '45 Episodes',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC7EPSw444O726-PYGKAVs3ABpjmmwori554e00MHxJ_9ac1kzDPCSYlu0T8C7kwfNuIzlUeQ5xHddjhWQwiXUo63duP-P-5EH21ys22ZnfqhG8IOQ5v37gu0D452zGV2st_zFXIbYOBtrfBxZMQ2OOMKuMK5yz7gDw5iYSLNehHcllJz0R67J9QtdpMLrXWsWOJLSJYSXtNmWlf2ogOsoU0cCuSOme-JsvG6d--QEXbcleb84Nh5jMcNPtecsfyOr89ANkn7hDbg',
    ),
  ];

  static const String _globalHeroImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD3z1s1vfRz2AGkOiITW97GtWEhZMUfP7VWMt2VBoFDhcdiwYbG9WdG1c_hJiWw3PBDgRhjn0082TyRPsJc_9xnCCyeNl0kUdi7jtnhAWVWgXd4jf_DOJJqoKKcUR-SAw_BGV1Z3_U9z0irxboGWgYeegQ1oYhCYFLbbFsoNg4tK5hAQp6cJ17wOVeC-4fhkw-zxe0qXtPJV-ZW3Rr5vg2pENNhQgtVBhvTXBqiyfmPE021R8WrXnx3Zt8IGsOa5I4AKsxmVzYbCA';

  static const String _kexpImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB_xDJNGtRfHGWrAO-tY1VmDHjnnaLeySsqKbq1kZRC0aVUMf5F7xPf881x1LlS6qP489n5LADIAkSkcMmS0wlMW9WMngr0Hu8e5e1X0uPKOqAH7D7eXn1rKmo9C1J7KVwy5XdsRt0Y9f_486WEbHhayI5h9jADDU2mH08Nfc5aNyFFRL3YSjQuiL_BXMXupo0iwkG-r25iSRisJ9_l30yk4y9U3bWqb0aV8OJ6QGvquAgY82dVsep6s4JVUJk-2QXw_u-hSnVD9A';

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onStateChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _pulseController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _selectStation({
    required String name,
    required String frequency,
    required String imageUrl,
  }) {
    setState(() {
      _activeStationName = name;
      _activeStationFreq = frequency;
      _activeStationImage = imageUrl;
      _isMiniPlayerVisible = true;
      _isMiniPlaying = true;
    });
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              top: topPadding + 64,
              bottom: bottomPadding + (_isMiniPlayerVisible ? 110 : 32),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DundaStaggeredEntrance(
                  delay: const Duration(milliseconds: 40),
                  child: _buildHeroFeaturedStation(),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 90),
                        child: _buildLocalFmSection(),
                      ),
                      const SizedBox(height: 36),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 140),
                        child: _buildGlobalHitsSection(),
                      ),
                      const SizedBox(height: 36),
                      DundaStaggeredEntrance(
                        delay: const Duration(milliseconds: 190),
                        child: _buildTalkAndPodcastsSection(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed TopAppBar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(topPadding),
          ),

          // Floating Audio Mini Player
          if (_isMiniPlayerVisible)
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomPadding + 16,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _buildFloatingMiniPlayer(),
                ),
              ),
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
          color: DundaColors.surface.withValues(alpha: 0.85),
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
                        color: DundaColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Radio',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineLg(
                        color: DundaColors.primary,
                      ).copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.94,
                    onTap: () {
                      Navigator.of(context).pushNamed('/radio-station');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(
                          color: DundaColors.primary.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 14,
                            color: DundaColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live Studio',
                            style: DundaTypography.labelSm(
                              color: DundaColors.primary,
                              fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }

  Widget _buildHeroFeaturedStation() {
    return SizedBox(
      height: 420,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColorFiltered(
            colorFilter: ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0, //
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0, 0, 0, 0.65, 0,
            ]),
            child: DundaNetworkImage(
              url: _heroStationImageUrl,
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
                  'Midnight Jazz FM',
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
                      '104.2 MHz',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.primary,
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
                      'Live Broadcast',
                      style: DundaTypography.bodyMd(
                        color: DundaColors.primary,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {
                        _selectStation(
                          name: 'Midnight Jazz FM',
                          frequency: '104.2 MHz',
                          imageUrl: _heroStationImageUrl,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DundaRadioStationScreen(
                              stationName: 'Midnight Jazz FM',
                              frequency: '104.2 MHz',
                              showTitle: 'Midnight Velvet Sessions',
                              hosts: 'with Elena Vance',
                              imageUrl: _heroStationImageUrl,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              DundaColors.primary,
                              DundaColors.primaryFixedDim,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: DundaElevation.emeraldGlow(
                            alpha: 0.25,
                            blur: 18,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              size: 20,
                              color: DundaColors.onPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'LISTEN NOW',
                              style: DundaTypography.labelMd(
                                color: DundaColors.onPrimary,
                                fontWeight: FontWeight.w800,
                              ).copyWith(letterSpacing: 1.0),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {
                        setState(() {
                          _isInMyList = !_isInMyList;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _isInMyList
                              ? DundaColors.primary.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(
                            color: _isInMyList
                                ? DundaColors.primary
                                : DundaColors.outlineVariant
                                    .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          _isInMyList ? 'SAVED' : 'MY LIST',
                          style: DundaTypography.labelMd(
                            color: _isInMyList
                                ? DundaColors.primary
                                : DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ).copyWith(letterSpacing: 1.0),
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
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionLabel,
    VoidCallback? onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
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
              title.toUpperCase(),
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
        ),
        if (actionLabel != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionLabel.toUpperCase(),
              style: DundaTypography.labelSm(
                color: DundaColors.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocalFmSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(
          title: 'Local FM',
          actionLabel: 'View All',
          onActionTap: () {
            Navigator.of(context).pushNamed('/radio-station');
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 256,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _localStations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final station = _localStations[index];
              final isSelected = _activeStationName == station.name;
              return PressableScaleButton(
                pressedScale: 0.96,
                onTap: () => _selectStation(
                  name: station.name,
                  frequency: station.frequency,
                  imageUrl: station.imageUrl,
                ),
                child: SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected
                                ? Border.all(
                                    color: DundaColors.primary,
                                    width: 1.5,
                                  )
                                : null,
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
                              DundaNetworkImage(
                                url: station.imageUrl,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                      sigmaX: 10,
                                      sigmaY: 10,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      color: DundaColors.surfaceContainerHighest
                                          .withValues(alpha: 0.85),
                                      child: Text(
                                        station.frequency,
                                        style: DundaTypography.labelSm(
                                          color: DundaColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: DundaColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    isSelected && _isMiniPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 22,
                                    color: DundaColors.onPrimary,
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
                          color: isSelected
                              ? DundaColors.primary
                              : DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.graphic_eq_rounded,
                            size: 13,
                            color: DundaColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              station.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ),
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

  Widget _buildGlobalHitsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(title: 'Global Hits'),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            if (isWide) {
              return SizedBox(
                height: 380,
                child: Row(
                  children: [
                    Expanded(flex: 2, child: _buildBbcHeroCard()),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          Expanded(child: _buildKexpCard()),
                          const SizedBox(height: 14),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(child: _buildNrjCard()),
                                const SizedBox(width: 14),
                                Expanded(child: _buildTripleJCard()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                SizedBox(height: 230, child: _buildBbcHeroCard()),
                const SizedBox(height: 12),
                SizedBox(height: 140, child: _buildKexpCard()),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(height: 150, child: _buildNrjCard()),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(height: 150, child: _buildTripleJCard()),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBbcHeroCard() {
    return PressableScaleButton(
      pressedScale: 0.98,
      onTap: () => _selectStation(
        name: 'BBC Radio 1',
        frequency: '98.8 MHz',
        imageUrl: _globalHeroImageUrl,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          boxShadow: DundaElevation.cardHigh,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DundaNetworkImage(
              url: _globalHeroImageUrl,
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    DundaColors.surfaceContainerLowest.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.primary.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'TRENDING NOW',
                      style: DundaTypography.labelSm(
                        color: DundaColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'BBC RADIO 1',
                    style: DundaTypography.headlineLg(
                      color: DundaColors.onSurface,
                    ).copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.public_rounded,
                        size: 14,
                        color: DundaColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '98.8 MHz • Global Pop & Dance',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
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
    );
  }

  Widget _buildKexpCard() {
    return PressableScaleButton(
      pressedScale: 0.98,
      onTap: () => _selectStation(
        name: 'KEXP 90.3',
        frequency: '90.3 MHz',
        imageUrl: _kexpImageUrl,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHighest.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: DundaColors.outlineVariant.withValues(alpha: 0.25),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            const SizedBox(
              width: 112,
              height: double.infinity,
              child: DundaNetworkImage(
                url: _kexpImageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KEXP 90.3',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Independent & Alternative Music',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.graphic_eq_rounded,
                          size: 15,
                          color: DundaColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'LIVE: AFTERNOON SHOW',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(
                              color: DundaColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNrjCard() {
    return PressableScaleButton(
      pressedScale: 0.96,
      onTap: () => _selectStation(
        name: 'NRJ Radio',
        frequency: '100.3 MHz',
        imageUrl: _miniPlayerImageUrl,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: DundaColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.radio_rounded,
                color: DundaColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'NRJ RADIO',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Hit Music Only',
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
  }

  Widget _buildTripleJCard() {
    return PressableScaleButton(
      pressedScale: 0.96,
      onTap: () => _selectStation(
        name: 'Triple J',
        frequency: '105.7 MHz',
        imageUrl: _miniPlayerImageUrl,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: DundaColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: DundaColors.primary,
                shape: BoxShape.circle,
                boxShadow: DundaElevation.emeraldGlow(
                  alpha: 0.30,
                  blur: 16,
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.play_arrow_rounded,
                color: DundaColors.onPrimary,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'TRIPLE J',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.titleSm(
                color: DundaColors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'New Music First',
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
  }

  Widget _buildTalkAndPodcastsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildTalkRadioColumn()),
              const SizedBox(width: 28),
              Expanded(child: _buildPodcastsColumn()),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTalkRadioColumn(),
            const SizedBox(height: 36),
            _buildPodcastsColumn(),
          ],
        );
      },
    );
  }

  Widget _buildTalkRadioColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(title: 'Talk Radio'),
        const SizedBox(height: 16),
        for (int i = 0; i < _talkShows.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          PressableScaleButton(
            pressedScale: 0.98,
            onTap: () => _selectStation(
              name: _talkShows[i].title,
              frequency: 'Talk Live',
              imageUrl: _talkShows[i].imageUrl,
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                boxShadow: DundaElevation.cardLow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: DundaNetworkImage(
                      url: _talkShows[i].imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _talkShows[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.titleSm(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _talkShows[i].subtitle,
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
                  const Icon(
                    Icons.more_vert_rounded,
                    color: DundaColors.onSurfaceVariant,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPodcastsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(title: 'Podcasts'),
        const SizedBox(height: 16),
        Row(
          children: [
            for (int i = 0; i < _podcasts.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: PressableScaleButton(
                  pressedScale: 0.96,
                  onTap: () => _selectStation(
                    name: _podcasts[i].title,
                    frequency: _podcasts[i].episodes,
                    imageUrl: _podcasts[i].imageUrl,
                  ),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: DundaElevation.cardLow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DundaNetworkImage(
                            url: _podcasts[i].imageUrl,
                            fit: BoxFit.cover,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.15),
                                  Colors.black.withValues(alpha: 0.78),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _podcasts[i].title.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _podcasts[i].episodes.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFloatingMiniPlayer() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHighest.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: DundaColors.primary.withValues(alpha: 0.18),
            ),
            boxShadow: DundaElevation.cardHigh,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: DundaColors.surfaceContainerLow,
                ),
                clipBehavior: Clip.antiAlias,
                child: DundaNetworkImage(
                  url: _activeStationImage,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DundaRadioStationScreen(
                          stationName: _activeStationName,
                          frequency: _activeStationFreq,
                          imageUrl: _activeStationImage,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _activeStationName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Live Now • $_activeStationFreq',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PressableScaleButton(
                pressedScale: 0.90,
                onTap: () {
                  setState(() {
                    _isMiniPlaying = !_isMiniPlaying;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    _isMiniPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: DundaColors.onSurface,
                    size: 22,
                  ),
                ),
              ),
              PressableScaleButton(
                pressedScale: 0.90,
                onTap: () {
                  setState(() {
                    _isMiniFavorited = !_isMiniFavorited;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    _isMiniFavorited
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _isMiniFavorited
                        ? DundaColors.primary
                        : DundaColors.onSurface,
                    size: 20,
                  ),
                ),
              ),
              PressableScaleButton(
                pressedScale: 0.90,
                onTap: () {
                  setState(() {
                    _isMiniPlayerVisible = false;
                  });
                },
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
    );
  }
}

class _RadioStationItem {
  final String name;
  final String frequency;
  final String subtitle;
  final String imageUrl;

  const _RadioStationItem({
    required this.name,
    required this.frequency,
    required this.subtitle,
    required this.imageUrl,
  });
}

class _TalkRadioItem {
  final String title;
  final String subtitle;
  final String imageUrl;

  const _TalkRadioItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

class _PodcastItem {
  final String title;
  final String episodes;
  final String imageUrl;

  const _PodcastItem({
    required this.title,
    required this.episodes,
    required this.imageUrl,
  });
}
