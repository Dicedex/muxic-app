import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';

class DundaNowPlayingStudioScreen extends StatefulWidget {
  const DundaNowPlayingStudioScreen({super.key});

  @override
  State<DundaNowPlayingStudioScreen> createState() =>
      _DundaNowPlayingStudioScreenState();
}

class _VuBarConfig {
  final double initialHeight;
  final Color color;
  final int durationMs;
  final bool hasPulse;

  const _VuBarConfig({
    required this.initialHeight,
    required this.color,
    required this.durationMs,
    this.hasPulse = false,
  });
}

class _StationShelfData {
  final String frequency;
  final String title;
  final String subtitle;
  final String imageUrl;
  final bool isActive;

  const _StationShelfData({
    required this.frequency,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.isActive = false,
  });
}

class _DundaNowPlayingStudioScreenState
    extends State<DundaNowPlayingStudioScreen>
    with SingleTickerProviderStateMixin {
  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _profileAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const String _liveHostImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBuGRYI3qOrL69GdcjMBJY9U9olzrOvfXwCkx3IVtOVteknVeEwp2DODNcbbH0QL5SE6ghKcEt6whNiJc9DI4MnMptEtWnMejXxs8V6Gw_onRuDnyVbMfPnMPwgb55LNQ07V2vTe1ZqwiquA0KhV6pzQVnpAnO2Lmz2te6Phzyw2dTJlwlf_0WRUz-_dud4Ig_tCtIiMFfoUSq872x-tkabMfHPYMiM1dMsIrdPI28';

  static const List<double> _vuPossibleHeights = [
    16,
    24,
    32,
    40,
    48,
    28,
    44,
  ];

  static const List<_VuBarConfig> _vuBarConfigs = [
    _VuBarConfig(
      initialHeight: 16,
      color: DundaColors.secondaryContainer,
      durationMs: 150,
      hasPulse: true,
    ),
    _VuBarConfig(
      initialHeight: 32,
      color: DundaColors.secondaryContainer,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 44,
      color: DundaColors.primary,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 28,
      color: DundaColors.secondaryContainer,
      durationMs: 200,
    ),
    _VuBarConfig(
      initialHeight: 40,
      color: DundaColors.primary,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 48,
      color: DundaColors.secondary,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 36,
      color: DundaColors.secondaryContainer,
      durationMs: 200,
    ),
    _VuBarConfig(
      initialHeight: 44,
      color: DundaColors.primary,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 24,
      color: DundaColors.secondaryContainer,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 40,
      color: DundaColors.secondary,
      durationMs: 200,
    ),
    _VuBarConfig(
      initialHeight: 48,
      color: DundaColors.primary,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 32,
      color: DundaColors.secondaryContainer,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 20,
      color: DundaColors.secondaryContainer,
      durationMs: 200,
    ),
    _VuBarConfig(
      initialHeight: 44,
      color: DundaColors.secondary,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 36,
      color: DundaColors.primary,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 28,
      color: DundaColors.secondaryContainer,
      durationMs: 200,
    ),
    _VuBarConfig(
      initialHeight: 48,
      color: DundaColors.error,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 40,
      color: DundaColors.primary,
      durationMs: 150,
    ),
    _VuBarConfig(
      initialHeight: 32,
      color: DundaColors.secondaryContainer,
      durationMs: 100,
    ),
    _VuBarConfig(
      initialHeight: 16,
      color: DundaColors.secondaryContainer,
      durationMs: 200,
    ),
  ];

  static const List<_StationShelfData> _stations = [
    _StationShelfData(
      frequency: '98.9 FM',
      title: 'HOT FM • Lusaka',
      subtitle: 'Currently Tuning',
      isActive: true,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCrCrnXzKLQDcZcks43UbenDho8NvL57Z3YOPg1jVLOVtWoG6A73vp3DwPXPYrOCstI_YI_QVR2SVHqmWTIvxG4irJKLvsCcFcXEvrtzwjgzztCNCrPM2OJxOQsf8Rh_TJrIyK5E_qGFcoLzrUVrXguXRaoIe6RFcx2gWKeR3i3YsFw_763PAEXM0pCYOVxi5AxVSe8TJcjT_Zzj_BFVm-g83MjDCFdrsJw0-kRzZ4',
    ),
    _StationShelfData(
      frequency: '89.5 FM',
      title: 'Phoenix FM • Lusaka',
      subtitle: 'Breakfast Buzz',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB64xoj-AmNj-2wYL6_rwWKZrKhyocJ-4o3vJNPPiKsyHtaj785XdKpKP9-zkOC1b8vE_tnfqLdnUqgy8Z0PAXGNQjsNE1adGsyywPrE3KB44olBazUD-4qoNV-Cnqa4_hFy8usKBONJwQbS1xkFr3lZeY9V26fQUN150f0g-QsyfeJiyNu-k0khdunFBAWQdwExGLgwa7t8dRdxwpfHmAcCdo33sp8wghds99qR5g',
    ),
    _StationShelfData(
      frequency: '100.5 FM',
      title: 'Q-FM • Lusaka',
      subtitle: 'Afrobeats Top 40',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAhZ9UiyaE9CJ-FTO7ET4fH-x2hc-00Ml3qrz4H-WL2G5G2qy_WwcoqVJu-6hPkrk2-IA4r0KRrvvDjxL74wM60ylLjyLqKedK2Pe5Bw74h3M5-H7J1OC8YRpIg_5w_SQmQJcqw3roqCmKw8oxvngWysIIQQ_HH9Sq6Y9sA05OcRa8LeRJMttQhrcLIpdXW9mhRZ8GUPv6Yc4-4HRONKGnOL5o0stFfYJRC_z_l_N8',
    ),
    _StationShelfData(
      frequency: '87.7 FM',
      title: 'Flava FM • Copperbelt',
      subtitle: 'Kitwe Sound Clash',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAJpPnFub2AmtGg7uUd-ERLTMMqcx72wzGjBZx_GtoPmmpNg0XMeLCmkYMTH2KC4uIUNhfSls0BgsYopS93jLP_NvK3GH8VuX3H-kYXQSJedH5jpF0vFVgI0bwY6DgkM7NUS3Bo-KfSPGjKRxWXGtBINs3K9-ddGWUXVy1jzv4LTv5dBaRhQPe6zScyRx7xzxlJMybFy8ZOQNVVSAKCXMCUGXREu16fYThI8-uZHUk',
    ),
    _StationShelfData(
      frequency: '88.5 FM',
      title: 'Sun FM • Ndola',
      subtitle: 'Golden Mornings',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDp--LOeQSOn0KABwTct7RSYZsIo2GOeol2QHfLdyOvnyxjA9YuYT8UwnjkJpO4SPTJL9WuWhatQBkTfVbxWzV8WUHBPycEHeIAVimwX72H0GyOygkRYhDjWusgWi0_zR0l8Bflu-mxdceITjnr7ZJSVYIY2zH_SfxQATFDr81BCW2oGK0DRBYxQHjhkMGLnF3GoiaFcfmx29i1xOvDpUazVefWHheOcowzaKbxKt0',
    ),
    _StationShelfData(
      frequency: '92.2 FM',
      title: 'ZNBC Radio 4 • National',
      subtitle: 'National Rhythm Jam',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuB9D6CmvEKA14V_eDQ0cMmTudqHNhwPPB_UGlXFlQGQInp6iUA3DsJO6PYT9eMiyq36N4W4rX87vq5YyjHNMNy7bBFsE_qicp5GQw49DGW6txJGjGmT6MKtFgYXNpF8fY-PpMrDssizpMmWPE3qZI4d7HVwk1hVFyi_kneqta6Tpqz_ltP4j4HLJ99mpwvUajSMgeHLmXGXJN4qydt_ZbCgUI3uxAMwA8y8Kr3vRkA',
    ),
  ];

  late final List<double> _vuHeights;
  final math.Random _random = math.Random();
  Timer? _vuTimer;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _vuHeights = _vuBarConfigs.map((c) => c.initialHeight).toList();

    // 6-second continuous spin for the Now Playing album icon
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    // 280ms VU meter jitter simulation matching the HTML script
    _vuTimer = Timer.periodic(const Duration(milliseconds: 280), (_) {
      if (!mounted) return;
      setState(() {
        for (int i = 0; i < _vuHeights.length; i++) {
          _vuHeights[i] = _vuPossibleHeights[
              _random.nextInt(_vuPossibleHeights.length)];
        }
      });
    });
  }

  @override
  void dispose() {
    _vuTimer?.cancel();
    _spinController.dispose();
    super.dispose();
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
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Studio Content (pt-16 pb-safe + pb-24)
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(
                top: topPadding + 64,
                bottom: bottomPadding + 96, // pb-24 (6rem = 96px)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Studio Control Bar
                  _buildTopStudioControlBar(),

                  // Studio Live Deck / Tactile Console Area
                  _buildStudioLiveConsoleDeck(),

                  // Currently Live Show & Host Details
                  _buildLiveShowHostCard(),

                  // Real-Time Audio Recognition Pill (Shazam-like moment)
                  _buildAudioRecognitionPill(),

                  // Station Carousel Shelf
                  _buildStationCarouselShelf(),

                  // Live Studio Chat & Community Reactions Drawer
                  _buildLiveStudioChatDrawer(),
                ],
              ),
            ),
          ),

          // Fixed Top Header (header)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedTopHeader(topPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTopHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.80),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Go Back + Dunda Logo (gap-space-xs = 4px)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StudioHeaderIconButton(
                        icon: Icons.arrow_back_rounded,
                        size: 24,
                        onTap: _goBack,
                      ),
                      const SizedBox(width: 8), // gap-space-xs + ml-space-xs
                      SizedBox(
                        height: 28, // h-7
                        width: 28,
                        child: Image.network(
                          _dundaLogoUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.graphic_eq_rounded,
                            color: DundaColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Center: Now Playing Studio
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4), // px-space-xs
                      child: Text(
                        'Now Playing Studio',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ),

                  // Right: More Options + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StudioHeaderIconButton(
                        icon: Icons.more_vert_rounded,
                        size: 22,
                        onTap: () {},
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                      Container(
                        width: 32, // w-8
                        height: 32, // h-8
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network(
                          _profileAvatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: DundaColors.surfaceContainerHigh,
                            child: const Icon(
                              Icons.person,
                              size: 18,
                              color: DundaColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopStudioControlBar() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        top: 4, // pt-space-xs
        bottom: 8, // pb-space-sm
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back to Music pill
          _MusicModePillButton(
            onTap: _goBack,
          ),

          // Indicators: Low Data + Pulsing ON AIR
          Flexible(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
              // 48 kbps AAC+ pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, // px-2.5
                  vertical: 4, // py-1
                ),
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.signal_cellular_alt_rounded,
                      size: 12,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 4), // gap-1
                    Flexible(
                      child: Text(
                        'Data Saver',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs

              // ON AIR pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // px-3
                  vertical: 4, // py-1
                ),
                decoration: BoxDecoration(
                  color: DundaColors.errorContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF3B30).withValues(alpha: 0.55),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 8,
                      height: 8,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const PingDot(
                            size: 8,
                            color: Color(0xFFF87171), // bg-red-400
                          ),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: DundaColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6), // gap-1.5
                    Text(
                      'ON AIR',
                      style: DundaTypography.labelSm(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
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

  Widget _buildStudioLiveConsoleDeck() {
    return Container(
      margin: const EdgeInsets.only(
        left: 16, // mx-gutter
        right: 16,
        top: 4, // mt-space-xs
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Ambient Studio Heat Gradient Glows
          // -top-16 (-64) -right-16 (-64) w-48 h-48 (192x192) bg-secondary-container/15 blur-3xl
          Positioned(
            top: -64,
            right: -64,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 192,
                height: 192,
                color: DundaColors.secondaryContainer.withValues(alpha: 0.15),
                blurSigma: 48,
              ),
            ),
          ),
          // -bottom-20 (-80) -left-16 (-64) w-52 h-52 (208x208) bg-secondary/10 blur-3xl
          Positioned(
            bottom: -80,
            left: -64,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 208,
                height: 208,
                color: DundaColors.secondary.withValues(alpha: 0.10),
                blurSigma: 48,
              ),
            ),
          ),

          // Console Inner Padding (p-space-lg = 16px, gap-space-md = 12px)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Frequency Readout & Station Identity
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '98.9',
                                style: DundaTypography.displayLgMobile(
                                  color: DundaColors.secondaryFixed,
                                ),
                              ),
                              const SizedBox(width: 4), // gap-space-xs
                              Flexible(
                                child: Text(
                                  'MHZ FM',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelFreq(
                                    color: DundaColors.secondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2), // mt-0.5
                          Row(
                            children: [
                              const Icon(
                                Icons.cell_tower_rounded,
                                size: 16,
                                color: DundaColors.secondaryContainer,
                              ),
                              const SizedBox(width: 6), // gap-1.5
                              Flexible(
                                child: Text(
                                  'HOT FM LUSAKA',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '"The Red Hot Station - 24/7 Energy"',
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ).copyWith(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),

                    // Quick Audio Signal Meter Indicator
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'CLEAR FM',
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondaryFixed,
                          ),
                        ),
                        const SizedBox(height: 4), // gap-1
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // px-2
                            vertical: 4, // py-1
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _buildSignalBar(12, DundaColors.primary),
                              const SizedBox(width: 2), // gap-0.5
                              _buildSignalBar(14, DundaColors.primary),
                              const SizedBox(width: 2),
                              _buildSignalBar(16, DundaColors.primary),
                              const SizedBox(width: 2),
                              _buildSignalBar(
                                  12, DundaColors.secondaryContainer),
                              const SizedBox(width: 2),
                              _buildSignalBar(8, DundaColors.error),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12), // gap-space-md

                // 2. Glowing VU Meter / Analog Soundwave Spectrum Analyzer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8), // p-space-sm
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'LIVE SOUND',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'CLEAR SOUND',
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondaryContainer,
                              ).copyWith(fontFamily: 'monospace'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4), // gap-1
                      SizedBox(
                        height: 48, // h-12
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 0; i < _vuBarConfigs.length; i++) ...[
                                if (i > 0) const SizedBox(width: 2), // gap-[2px]
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: Duration(
                                      milliseconds: _vuBarConfigs[i].durationMs,
                                    ),
                                    curve: Curves.easeInOut,
                                    height: _vuHeights[i],
                                    decoration: BoxDecoration(
                                      color: _vuBarConfigs[i].color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12), // gap-space-md

                // 3. Analog Frequency Dial / Tape Tuner Scrubbing Deck
                Column(
                  children: [
                    // Top Frequency Scale Labels
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '88.0',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '92.5',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '96.0',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '98.9',
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '102.4',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '107.8',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6), // gap-1.5

                    // Scrollable Analog Tuner Track (#tuner-track)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final trackWidth = constraints.maxWidth;
                        return Container(
                          width: double.infinity,
                          height: 48, // h-12
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8), // rounded-lg
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // 19 Graduation Ruler Ticks
                              Positioned.fill(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12, // px-3
                                  ),
                                  child: Opacity(
                                    opacity: 0.40,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        for (int i = 0; i < 19; i++)
                                          Container(
                                            width: 2, // w-0.5
                                            height: i % 3 == 0 ? 24 : 12, // h-6 / h-3
                                            color: i % 3 == 0
                                                ? DundaColors.onSurface
                                                : DundaColors.onSurfaceVariant,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Glowing Amber Indicator Needle at left-[62%] -translate-x-1/2
                              Positioned(
                                left: (trackWidth * 0.62) - 16,
                                top: 0,
                                bottom: 0,
                                width: 32, // w-8
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4), // py-1
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const CustomPaint(
                                        size: Size(8, 5),
                                        painter: _NeedleTrianglePainter(
                                          color: DundaColors.secondaryContainer,
                                          pointingDown: true,
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          width: 2.5,
                                          decoration: BoxDecoration(
                                            color:
                                                DundaColors.secondaryContainer,
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFD6C00)
                                                    .withValues(alpha: 0.90),
                                                blurRadius: 8,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const CustomPaint(
                                        size: Size(8, 5),
                                        painter: _NeedleTrianglePainter(
                                          color: DundaColors.secondaryContainer,
                                          pointingDown: false,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6), // gap-1.5

                    // Bottom Fine Scan & Drag Helper Labels
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.tune_rounded,
                                size: 13,
                                color: DundaColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4), // gap-1
                              Text(
                                'Fine Scan',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Drag tuner ribbon to switch channels',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: DundaTypography.labelSm(
                                color: DundaColors.secondaryFixedDim,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildSignalBar(double height, Color color) {
    return Container(
      width: 6, // w-1.5
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildLiveShowHostCard() {
    return Container(
      margin: const EdgeInsets.only(
        left: 16, // mx-gutter
        right: 16,
        top: 12, // mt-space-md
      ),
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                // 48x48 Host Photo
                Container(
                  width: 48, // w-12
                  height: 48, // h-12
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        _liveHostImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: DundaColors.surfaceContainerLowest,
                          child: const Icon(
                            Icons.headset_mic_rounded,
                            color: DundaColors.secondary,
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.60),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 10, // w-2.5
                          height: 10, // h-2.5
                          decoration: const BoxDecoration(
                            color: DundaColors.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12), // gap-space-md
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIVE PROGRAMME',
                        style: DundaTypography.labelSm(
                          color: DundaColors.secondaryFixed,
                        ),
                      ),
                      Text(
                        'Late Night Drive with Master KG & DJ LBC',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Lusaka Studio 1 • Phone lines open',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12), // gap-space-md
          _VolumeTransportButton(
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildAudioRecognitionPill() {
    return Container(
      margin: const EdgeInsets.only(
        left: 16, // mx-gutter
        right: 16,
        top: 8, // mt-space-sm
      ),
      padding: const EdgeInsets.all(8), // p-space-sm
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 36, // w-9
                  height: 36, // h-9
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  alignment: Alignment.center,
                  child: RotationTransition(
                    turns: _spinController,
                    child: const Icon(
                      Icons.album_outlined,
                      size: 20,
                      color: DundaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8), // gap-space-sm
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'NOW PLAYING',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.labelSm(
                                color: DundaColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6), // gap-1.5
                          const PingDot(
                            size: 6, // w-1.5 h-1.5
                            color: DundaColors.primary,
                          ),
                        ],
                      ),
                      Text(
                        'Chef 187 - Petticoat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.titleSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8), // gap-space-sm
          PressableScaleButton(
            pressedScale: 0.95,
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // px-3
                vertical: 6, // py-1.5
              ),
              decoration: BoxDecoration(
                color: DundaColors.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.library_add_outlined,
                    size: 16,
                    color: DundaColors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4), // gap-1
                  Text(
                    '+ Save Song',
                    style: DundaTypography.labelMd(
                      color: DundaColors.onPrimaryContainer,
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

  Widget _buildStationCarouselShelf() {
    return Padding(
      padding: const EdgeInsets.only(top: 24), // mt-space-xl
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.radio_outlined,
                        size: 18,
                        color: DundaColors.secondaryContainer,
                      ),
                      const SizedBox(width: 6), // gap-1.5
                      Flexible(
                        child: Text(
                          'Broadcasting Live',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '6 Tuned In',
                  style: DundaTypography.labelMd(
                    color: DundaColors.secondaryFixed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(
              left: 16, // px-gutter
              right: 16,
              bottom: 4, // pb-space-xs
            ),
            child: Row(
              children: [
                for (int i = 0; i < _stations.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12), // gap-space-md
                  _StationShelfCard(station: _stations[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStudioChatDrawer() {
    return Container(
      margin: const EdgeInsets.only(
        left: 16, // mx-gutter
        right: 16,
        top: 24, // mt-space-xl
      ),
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16), // rounded-t-2xl
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of Community Drawer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.forum_outlined,
                      size: 20,
                      color: DundaColors.secondaryContainer,
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Text(
                        'Studio Wire',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 4), // gap-space-xs
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, // px-2
                          vertical: 2, // py-0.5
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '4.2k Active',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              ),
              const SizedBox(width: 8),
              Text(
                'Lusaka & Kitwe Live',
                style: DundaTypography.labelSm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // gap-space-md

          // Chat Stream Snippets
          Column(
            children: [
              // Comment 1
              _buildChatCommentItem(
                initials: 'MK',
                avatarBg: DundaColors.secondaryContainer.withValues(alpha: 0.20),
                avatarFg: DundaColors.secondaryFixed,
                author: 'Mutale K.',
                meta: 'UNZA Great East • 1m ago',
                message:
                    'Banger tune DJ LBC! Big shoutout from UNZA campus 4th floor 🔥🇿🇲',
              ),
              const SizedBox(height: 4), // gap-space-xs
              // Comment 2
              _buildChatCommentItem(
                initials: 'CC',
                avatarBg: DundaColors.primary.withValues(alpha: 0.20),
                avatarFg: DundaColors.primary,
                author: 'Chanda from Kitwe',
                meta: 'Parklands • 3m ago',
                message:
                    'Requesting Yo Maps next please! Big greetings to the whole Copperbelt family tuning in 🙏',
              ),
            ],
          ),
          const SizedBox(height: 12), // gap-space-md

          // Quick Emoji Reaction Bar (pt-space-xs = 4px)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _EmojiReactionButton(emoji: '🔥'),
                    SizedBox(width: 8), // gap-2
                    _EmojiReactionButton(emoji: '❤️'),
                    SizedBox(width: 8),
                    _EmojiReactionButton(emoji: '🇿🇲'),
                    SizedBox(width: 8),
                    _EmojiReactionButton(emoji: '👏'),
                  ],
                ),
                const SizedBox(width: 8),
                // Direct Call-In / WhatsApp Shoutout Studio CTA
                 Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {},
                      child: Container(
                        height: 40, // h-10
                        padding: const EdgeInsets.symmetric(horizontal: 12), // px-space-md
                        decoration: BoxDecoration(
                          color: DundaColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.mic_none_rounded,
                              size: 18,
                              color: DundaColors.onSecondaryContainer,
                            ),
                            const SizedBox(width: 6), // gap-1.5
                            Flexible(
                              child: Text(
                                'WhatsApp Shoutout',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatCommentItem({
    required String initials,
    required Color avatarBg,
    required Color avatarFg,
    required String author,
    required String meta,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(8), // p-space-sm
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8), // rounded-lg
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28, // w-7
            height: 28, // h-7
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: DundaTypography.labelSm(
                color: avatarFg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8), // gap-space-sm
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6), // gap-1.5
                    Flexible(
                      child: Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2), // mt-0.5
                Text(
                  message,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioHeaderIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _StudioHeaderIconButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  State<_StudioHeaderIconButton> createState() =>
      _StudioHeaderIconButtonState();
}

class _StudioHeaderIconButtonState extends State<_StudioHeaderIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44, // w-11
          height: 44, // h-11
          child: Center(
            child: Icon(
              widget.icon,
              size: widget.size,
              color: _isHovered
                  ? DundaColors.onSurface
                  : DundaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _MusicModePillButton extends StatefulWidget {
  final VoidCallback onTap;

  const _MusicModePillButton({required this.onTap});

  @override
  State<_MusicModePillButton> createState() => _MusicModePillButtonState();
}

class _MusicModePillButtonState extends State<_MusicModePillButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            horizontal: 12, // px-space-md
            vertical: 4, // py-space-xs
          ),
          decoration: BoxDecoration(
            color: _isHovered
                ? DundaColors.surfaceBright
                : DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.arrow_back_rounded,
                size: 16,
                color: DundaColors.primary,
              ),
              const SizedBox(width: 4), // gap-space-xs
              Text(
                'Music Mode',
                style: DundaTypography.labelMd(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w600,
                ).copyWith(letterSpacing: -0.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VolumeTransportButton extends StatefulWidget {
  final VoidCallback onTap;

  const _VolumeTransportButton({required this.onTap});

  @override
  State<_VolumeTransportButton> createState() => _VolumeTransportButtonState();
}

class _VolumeTransportButtonState extends State<_VolumeTransportButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: PressableScaleButton(
        pressedScale: 0.95,
        onTap: widget.onTap,
        child: Container(
          width: 40, // w-10
          height: 40, // h-10
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.volume_up_rounded,
            size: 20,
            color: _isHovered
                ? DundaColors.secondaryContainer
                : DundaColors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _StationShelfCard extends StatefulWidget {
  final _StationShelfData station;

  const _StationShelfCard({required this.station});

  @override
  State<_StationShelfCard> createState() => _StationShelfCardState();
}

class _StationShelfCardState extends State<_StationShelfCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    final bgColor = s.isActive
        ? DundaColors.surfaceContainerHigh
        : (_isHovered
            ? DundaColors.surfaceContainerHigh
            : DundaColors.surfaceContainer);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 176, // w-44
        padding: const EdgeInsets.all(8), // p-space-sm
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12), // rounded-xl
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: s.isActive ? 0.25 : 0.15),
              blurRadius: s.isActive ? 6 : 3,
              offset: Offset(0, s.isActive ? 3 : 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 96px (h-24) Image Box
            Container(
              width: double.infinity,
              height: 96, // h-24
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(8), // rounded-lg
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    s.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.radio_rounded,
                        color: DundaColors.secondary,
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.80),
                          Colors.black.withValues(alpha: s.isActive ? 0.30 : 0.20),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  // Top-left frequency pill
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, // px-2
                        vertical: 2, // py-0.5
                      ),
                      decoration: BoxDecoration(
                        color: s.isActive
                            ? DundaColors.secondaryContainer
                            : DundaColors.surfaceContainerLowest
                                .withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        s.frequency,
                        style: DundaTypography.labelSm(
                          color: s.isActive
                              ? DundaColors.onSecondaryContainer
                              : DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // Bottom-left station name
                  Positioned(
                    bottom: 6, // bottom-1.5
                    left: 8, // left-2
                    right: 8,
                    child: Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8), // gap-space-sm
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    s.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: s.isActive
                          ? DundaColors.secondary
                          : DundaColors.onSurfaceVariant,
                    ).copyWith(
                      fontWeight:
                          s.isActive ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (s.isActive)
                  Container(
                    width: 10, // w-2.5
                    height: 10, // h-2.5
                    decoration: const BoxDecoration(
                      color: DundaColors.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const Icon(
                    Icons.play_circle_outline_rounded,
                    size: 18,
                    color: DundaColors.onSurfaceVariant,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiReactionButton extends StatefulWidget {
  final String emoji;

  const _EmojiReactionButton({required this.emoji});

  @override
  State<_EmojiReactionButton> createState() => _EmojiReactionButtonState();
}

class _EmojiReactionButtonState extends State<_EmojiReactionButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 1.25 : 1.0, // active:scale-125
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 40, // w-10
            height: 40, // h-10
            decoration: BoxDecoration(
              color: _isHovered
                  ? DundaColors.surfaceBright
                  : DundaColors.surfaceContainerHigh,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              widget.emoji,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeedleTrianglePainter extends CustomPainter {
  final Color color;
  final bool pointingDown;

  const _NeedleTrianglePainter({
    required this.color,
    required this.pointingDown,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointingDown) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    } else {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _NeedleTrianglePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pointingDown != pointingDown;
}
