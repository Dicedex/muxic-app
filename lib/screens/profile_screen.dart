import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 7: Dunda — Profile, Micro-Pass Store & Data Guard Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_tab code.
class DundaProfileScreen extends StatefulWidget {
  const DundaProfileScreen({super.key});

  @override
  State<DundaProfileScreen> createState() => _DundaProfileScreenState();
}

class _DundaProfileScreenState extends State<DundaProfileScreen> {
  final DundaStateController _appState = DundaStateController.instance;

  // Interactive Stream Quality Target selector ('saver' | 'balanced' | 'studio')
  String _selectedQuality = 'saver';

  // Interactive Data Guard toggles
  bool _extremeLowBandwidthMode = true;
  bool _downloadOverWifiOnly = true;

  // Mini player state
  bool get _isMiniPlayerPlaying => _appState.isPlaying;
  bool get _isMiniPlayerFavorited => _appState.isCurrentTrackLiked;

  @override
  void initState() {
    super.initState();
    _appState.addListener(_onGlobalStateChanged);
  }

  @override
  void dispose() {
    _appState.removeListener(_onGlobalStateChanged);
    super.dispose();
  }

  void _onGlobalStateChanged() {
    if (mounted) setState(() {});
  }

  // Hover states
  bool _isManageBtnHovered = false;
  bool _isBuyPartyPassHovered = false;
  bool _isUpgradeVipHovered = false;
  bool _isLogoutHovered = false;

  static const String _brandLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _headerAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const String _chilesheProfilePortraitUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDnBD6U2uTso7WUb9yQj9yWAHYJ2UvsRwWECzwoxzkaLEHi4oohQn5zlr8KoXm8w-NgJOnAFJl_yS5uLR4LdDjhcjK6hEa-ml9J2fCvZXvK6a03Qm34U8gBkgLU1aLpOJ_waN8R_eMBgo-zEyKo5GIKJtHo5qQfX3KMwWjTLJf-oeTi2p0Nhp59PST8mjxKcPA-r0Thwk0MUYlCb0WwcmWI5P6__oNRwmNCYkxXpDE';

  static const List<String> _tippedArtistsAvatarUrls = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCsk0ykuYhoMpMcH2hSX-IAkSoOrp4F-kgQfGR07qG7ND3roO5STfzcehp7PCgeflMvEZ-flROUiXuPrOH0eZRLb4b-DB8gDfwGMMx02R0sD7zt6wIhCg6jAajf-NK_KN7rSsUTIMHiHhwErDk69xQfOWIPNa2vThLsfTQAxz9UOYM6HaNc78tn3PPOHmWAGrBMKMHY8rg59_p2Nul2byJL2rbJyiW4-MAyyIdBWNw',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuDPJVzh-9vm7c5dvH3wR5hAXgQw34D0c2IiJZpEAKF9J9Mpup39naUhNSr4OtdfmXftHw2SylYcSYgjabXjjlzcZLga3WXqzERzflnqSnZQjooShYpKL8TBG-ksyRwsWrXOXIVLbDL6Hy8hy9_FO_kEhyAo19BsndNbt0abO2EGYv_xnHxfMiO3RnE55Zzucqu17mjtajmKVMBuJvER6mhmfm1j7YN12aTHpFxyDPc',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCSTM5yLplsdvxqBmbGFYUlGM_99HXeTkUdzXHP6v2iyo9Kau1aqB1rzS_STfYfuKuNPM3-OWHpTiahb1lpv2hnA_Fe9yFO3JUlq56duqGNaGixYjsBYmp7cElopYflX7cbO9-bfgklhOCIZUNrH8NmLHpFYfwbq_FSRP2TjNxGFf9tfXVxjafTLu6xfbD5C6NQDLfWnQMJnznLZ-o_h-aG88czIReMetSxidVJEkY',
  ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Content (pt-16 pb-[148px])
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPadding + 64, // pt-16
                bottom: bottomPadding + 148, // pb-[148px]
              ),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16, // px-margin
                  right: 16,
                  bottom: 24, // pb-6
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12), // mt-space-md

                    // 1. USER PROFILE CARD
                    _buildUserProfileCard(),
                    const SizedBox(height: 16), // mt-space-lg

                    // 2. ACTIVE COMMUTER PASS BANNER
                    _buildActiveCommuterPassBanner(),
                    const SizedBox(height: 24), // mt-space-xl

                    // 3. MICRO-PASS STORE
                    _buildMicroPassStoreSection(),
                    const SizedBox(height: 24), // mt-space-xl

                    // 4. DUNDA DATA GUARD & NETWORK OPTIMIZER
                    _buildDataGuardSection(),
                    const SizedBox(height: 24), // mt-space-xl

                    // 5. LOCAL ARTIST TIPPING & COMMUNITY IMPACT
                    _buildArtistBoostImpactSection(),
                    const SizedBox(height: 24), // mt-space-xl

                    // 6. HARDWARE, STORAGE & APP SETTINGS LIST
                    _buildDeviceAndPreferencesSection(),
                    const SizedBox(height: 24), // mt-space-xl

                    // 7. LOGOUT / SWITCH USER
                    _buildLogoutFooterSection(),
                  ],
                ),
              ),
            ),
          ),

          // Fixed Top Header (h-16 px-gutter z-50)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedHeader(topPadding),
          ),

          // Floating Mini Player (fixed bottom-[68px] inset-x-0 z-40)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 68,
            child: _buildFloatingMiniPlayer(),
          ),

          // Fixed Bottom Navigation Bar (fixed bottom-0 w-full z-50)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  /// Fixed Top App Bar (`<header class="fixed top-0 w-full z-50...">`)
  Widget _buildFixedHeader(double topPadding) {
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
                  // Left: Brand Logo + DUNDA
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        _brandLogoUrl,
                        height: 32, // h-8
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.graphic_eq_rounded,
                          color: DundaColors.primaryContainer,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Text(
                        'DUNDA',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.primaryContainer,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                        ),
                      ),
                    ],
                  ),

                  // Center: Explore (exact match to HTML header)
                  Expanded(
                    child: Center(
                      child: Text(
                        'Explore',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                  ),

                  // Right: Data Saver Mode + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ProfileHoverIconButton(
                        icon: Icons.offline_bolt_outlined,
                        size: 20,
                        defaultColor: DundaColors.onSurfaceVariant,
                        hoverColor: DundaColors.primary,
                        onTap: () {},
                      ),
                      const SizedBox(width: 4), // ml-space-xs
                      Container(
                        width: 32, // w-8
                        height: 32, // h-8
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E676)
                                  .withValues(alpha: 0.20),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network(
                          _headerAvatarUrl,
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

  /// Section 1: USER PROFILE CARD
  Widget _buildUserProfileCard() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Ambient emerald halo glow behind avatar (-right-8 -top-8 w-32 h-32 bg-primary/10 blur-2xl)
          Positioned(
            right: -32,
            top: -32,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 128,
                height: 128,
                color: DundaColors.primary.withValues(alpha: 0.10),
                blurSigma: 20,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16), // p-space-lg
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar + User Details Row
                Row(
                  children: [
                    // 64x64 Avatar with VIP badge
                    SizedBox(
                      width: 64, // w-16
                      height: 64, // h-16
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00E676)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              _chilesheProfilePortraitUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: DundaColors.surfaceContainerHigh,
                                child: const Icon(
                                  Icons.person,
                                  size: 32,
                                  color: DundaColors.primary,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -4, // -bottom-1
                            right: -4, // -right-1
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6, // px-1.5
                                vertical: 2, // py-0.5
                              ),
                              decoration: BoxDecoration(
                                color: DundaColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(9999),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 3,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.stars_rounded,
                                    size: 10,
                                    color: DundaColors.onSecondaryContainer,
                                  ),
                                  const SizedBox(width: 2), // gap-0.5
                                  Text(
                                    'VIP',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSecondaryContainer,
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
                    const SizedBox(width: 12), // gap-space-md

                    // Name, Handle, MoMo Pill
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Chileshe Mwewa',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 4), // gap-space-xs
                              const Icon(
                                Icons.verified_rounded,
                                size: 18,
                                color: DundaColors.primaryContainer,
                              ),
                            ],
                          ),
                          Text(
                            '@chileshe_zed',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4), // mt-space-xs
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // px-2
                              vertical: 2, // py-0.5
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const _ProfilePulseWidget(
                                  child: SizedBox(
                                    width: 6, // w-1.5
                                    height: 6, // h-1.5
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: DundaColors.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6), // gap-1.5
                                Flexible(
                                  child: Text(
                                    '+260 97 •••• 412 (MTN MoMo Linked)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primary,
                                    ),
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
                const SizedBox(height: 16), // mt-space-lg

                // STATS MATRIX ROW (grid-cols-4)
                Container(
                  padding: const EdgeInsets.only(
                    top: 12, // pt-space-md
                    bottom: 8, // p-space-sm
                    left: 8,
                    right: 8,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatMatrixCell(
                          value: '342h',
                          valueColor: DundaColors.primaryContainer,
                          label: 'STREAMED',
                        ),
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                      Expanded(
                        child: _buildStatMatrixCell(
                          value: '84',
                          valueColor: DundaColors.onSurface,
                          label: 'STASHED',
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildStatMatrixCell(
                          value: '18',
                          valueColor: DundaColors.secondary,
                          label: 'SHOUTOUTS',
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildStatMatrixCell(
                          value: '6',
                          valueColor: DundaColors.tertiaryFixedDim,
                          label: 'BOOSTED',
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

  Widget _buildStatMatrixCell({
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: DundaTypography.headlineMd(
            color: valueColor,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2), // mt-0.5
        Text(
          label,
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  /// Section 2: ACTIVE COMMUTER PASS BANNER
  Widget _buildActiveCommuterPassBanner() {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-lg
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 4, // gap-space-xs
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // px-2
                            vertical: 2, // py-0.5
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6, // w-1.5
                                height: 6, // h-1.5
                                decoration: const BoxDecoration(
                                  color: DundaColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4), // gap-1
                              Text(
                                'ACTIVE',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.primaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // px-2
                            vertical: 2, // py-0.5
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            'MoMo Auto-Renew',
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4), // mt-space-xs
                    Text(
                      _appState.activePassName,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2), // mt-0.5
                    Text(
                      'Best sound • Unlimited saved songs • Radio shoutout perk',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8), // gap-space-sm
              Container(
                width: 40, // w-10
                height: 40, // h-10
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.electric_bolt_rounded,
                  size: 24,
                  color: DundaColors.primaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // mt-space-md

          // Countdown & Gauge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: DundaTypography.labelSm(
                      color: DundaColors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      const TextSpan(text: 'Expires in '),
                      TextSpan(
                        text: _appState.activePassExpiry,
                        style: DundaTypography.labelSm(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(_appState.activePassRemainingFraction * 100).round()}% Remaining',
                style: DundaTypography.labelSm(
                  color: DundaColors.primaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // mt-1.5
          Container(
            height: 8, // h-2
            width: double.infinity,
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(9999),
            ),
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.antiAlias,
            child: FractionallySizedBox(
              widthFactor: _appState.activePassRemainingFraction, // 58%
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.70),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16), // mt-space-lg

          // Renew Early & Manage Buttons
          Row(
            children: [
              Expanded(
                child: PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () {
                    _appState.activateOrExtendPass(
                      passName: '7-Day Unlimited Commuter',
                      expiryLabel: '10 Days, 14 Hours',
                      remainingFraction: 1.0,
                    );
                  },
                  child: Container(
                    height: 44, // h-11
                    decoration: BoxDecoration(
                      color: DundaColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF00E676).withValues(alpha: 0.30),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.autorenew_rounded,
                          size: 18,
                          color: DundaColors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6), // gap-1.5
                        Flexible(
                          child: Text(
                            'Renew Early (K25)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelMd(
                              color: DundaColors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8), // gap-space-sm
              MouseRegion(
                onEnter: (_) => setState(() => _isManageBtnHovered = true),
                onExit: (_) => setState(() => _isManageBtnHovered = false),
                child: PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () {
                    Navigator.of(context).pushNamed('/settings');
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 44, // h-11
                    padding: const EdgeInsets.symmetric(horizontal: 16), // px-4
                    decoration: BoxDecoration(
                      color: _isManageBtnHovered
                          ? DundaColors.surfaceVariant
                          : DundaColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.settings_suggest_outlined,
                          size: 18,
                          color: DundaColors.onSurface,
                        ),
                        const SizedBox(width: 4), // gap-1
                        Text(
                          'Manage',
                          style: DundaTypography.labelMd(
                            color: DundaColors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section 3: MICRO-PASS STORE
  Widget _buildMicroPassStoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Text(
          'Micro-Pass Store',
          style: DundaTypography.headlineLg(
            color: DundaColors.onSurface,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2), // mt-0.5
        Text(
          'Instant activation • Zero card required • Direct MoMo debits',
          style: DundaTypography.bodySm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12), // mt-space-md

        // Supported MoMo Channels
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              _buildMoMoChannelChip(
                dotColor: const Color(0xFFFFCC00),
                label: 'MTN MoMo',
              ),
              const SizedBox(width: 4), // gap-space-xs
              _buildMoMoChannelChip(
                dotColor: const Color(0xFFE60000),
                label: 'Airtel Money',
              ),
              const SizedBox(width: 4),
              _buildMoMoChannelChip(
                dotColor: const Color(0xFF00A859),
                label: 'Zamtel Kwacha',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12), // mt-space-md

        // Pass 1: 24-Hour Party Pass
        Container(
          padding: const EdgeInsets.all(12), // p-space-md
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '24-Hour Party Pass',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 4), // gap-space-xs
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8, // px-2
                                vertical: 2, // py-0.5
                              ),
                              decoration: BoxDecoration(
                                color: DundaColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Flexi',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2), // mt-0.5
                        Text(
                          'Perfect for weekend bashes and minibus rides',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'K5',
                        style: DundaTypography.headlineLg(
                          color: DundaColors.secondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '≈\$0.19',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12), // mt-space-md
              _buildPassPerkRow(
                icon: Icons.check_rounded,
                iconColor: DundaColors.secondary,
                text: 'Unlimited skips & zero audio interruptions',
              ),
              const SizedBox(height: 6), // gap-1.5
              _buildPassPerkRow(
                icon: Icons.check_rounded,
                iconColor: DundaColors.secondary,
                text: '1 Live FM Studio call-in queue priority ticket',
              ),
              const SizedBox(height: 12), // mt-space-md
              MouseRegion(
                onEnter: (_) => setState(() => _isBuyPartyPassHovered = true),
                onExit: (_) => setState(() => _isBuyPartyPassHovered = false),
                child: PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () {},
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 40, // h-10
                    decoration: BoxDecoration(
                      color: _isBuyPartyPassHovered
                          ? DundaColors.surfaceVariant
                          : DundaColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Buy with MoMo • K5',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12), // gap-space-md

        // Pass 2: 7-Day Commuter (POPULAR - Highlighted)
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E676).withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12), // p-space-md
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 96), // pr-24
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '7-Day Commuter',
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.primaryContainer,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2), // mt-0.5
                                Text(
                                  'Listen offline & clear radio playback',
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'K25',
                                style: DundaTypography.headlineLg(
                                  color: DundaColors.onSurface,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Weekly',
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12), // mt-space-md
                    _buildPassPerkRow(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: DundaColors.primary,
                      text:
                          'Unlimited Saved Songs (Phone or SD card)',
                    ),
                    const SizedBox(height: 6), // gap-1.5
                    _buildPassPerkRow(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: DundaColors.primary,
                      text: 'Zero-Data Mode (Listen with zero cellular balance)',
                    ),
                    const SizedBox(height: 6),
                    _buildPassPerkRow(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: DundaColors.primary,
                      text:
                          'Auto-save favorite morning radio shows on Wi-Fi',
                    ),
                    const SizedBox(height: 12), // mt-space-md
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {},
                      child: Container(
                        height: 44, // h-11
                        decoration: BoxDecoration(
                          color: DundaColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E676)
                                  .withValues(alpha: 0.25),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_outlined,
                              size: 18,
                              color: DundaColors.onPrimaryContainer,
                            ),
                            const SizedBox(width: 6), // gap-1.5
                            Flexible(
                              child: Text(
                                'Current Active Plan (Extend K25)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Top-Right Best Value Ribbon
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-3
                    vertical: 4, // py-1
                  ),
                  decoration: const BoxDecoration(
                    color: DundaColors.primaryContainer,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8), // rounded-bl-lg
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: DundaColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4), // gap-1
                      Text(
                        'BEST VALUE',
                        style: DundaTypography.labelSm(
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
        ),
        const SizedBox(height: 12), // gap-space-md

        // Pass 3: 30-Day VIP Studio Pass
        Container(
          padding: const EdgeInsets.all(12), // p-space-md
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 4, // gap-space-xs
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '30-Day VIP Studio Pass',
                              style: DundaTypography.headlineMd(
                                color: DundaColors.onSurface,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8, // px-2
                                vertical: 2, // py-0.5
                              ),
                              decoration: BoxDecoration(
                                color: DundaColors.tertiaryContainer
                                    .withValues(alpha: 0.30),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Best Sound',
                                style: DundaTypography.labelSm(
                                  color: DundaColors.tertiaryFixed,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2), // mt-0.5
                        Text(
                          'Support artists directly with our clearest sound',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'K80',
                        style: DundaTypography.headlineLg(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Monthly',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12), // mt-space-md
              _buildPassPerkRow(
                icon: Icons.check_rounded,
                iconColor: DundaColors.onSurfaceVariant,
                text: 'Studio Master 320kbps MP3 & FLAC Hi-Fi stream',
              ),
              const SizedBox(height: 6), // gap-1.5
              _buildPassPerkRow(
                icon: Icons.check_rounded,
                iconColor: DundaColors.onSurfaceVariant,
                text: 'Zero operator transaction fees on direct artist tips',
              ),
              const SizedBox(height: 6),
              _buildPassPerkRow(
                icon: Icons.check_rounded,
                iconColor: DundaColors.onSurfaceVariant,
                text: '48-hour early exclusive access to local Zambian drops',
              ),
              const SizedBox(height: 12), // mt-space-md
              MouseRegion(
                onEnter: (_) => setState(() => _isUpgradeVipHovered = true),
                onExit: (_) => setState(() => _isUpgradeVipHovered = false),
                child: PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: () {},
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 40, // h-10
                    decoration: BoxDecoration(
                      color: _isUpgradeVipHovered
                          ? DundaColors.surfaceVariant
                          : DundaColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Upgrade to 30-Day VIP • K80',
                      style: DundaTypography.labelMd(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoMoChannelChip({
    required Color dotColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12, // px-3
        vertical: 6, // py-1.5
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8, // w-2
            height: 8, // h-2
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6), // gap-1.5
          Text(
            label,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 14,
            color: DundaColors.primaryContainer,
          ),
        ],
      ),
    );
  }

  Widget _buildPassPerkRow({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: iconColor,
        ),
        const SizedBox(width: 8), // gap-2
        Expanded(
          child: Text(
            text,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  /// Section 4: DUNDA DATA GUARD & NETWORK OPTIMIZER
  Widget _buildDataGuardSection() {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-lg
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40, // w-10
                      height: 40, // h-10
                      decoration: BoxDecoration(
                        color: DundaColors.primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.data_saver_on_rounded,
                        size: 22,
                        color: DundaColors.primaryContainer,
                      ),
                    ),
                    const SizedBox(width: 8), // gap-space-sm
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Data Guard & Saver',
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Helps save your mobile data',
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, // px-2.5
                  vertical: 4, // py-1
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '1.82 GB Saved',
                  style: DundaTypography.labelSm(
                    color: DundaColors.primaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // mt-space-md

          // Data Split Graph
          Container(
            padding: const EdgeInsets.all(12), // p-space-md
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Mobile Data Saved This Month',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '1,864 MB',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.primaryContainer,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8), // mb-2
                Container(
                  height: 12, // h-3
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 62, // 62% Opus Compression
                        child: Container(color: DundaColors.primaryContainer),
                      ),
                      Expanded(
                        flex: 38, // 38% Offline Vault Stash
                        child: Container(color: DundaColors.secondaryContainer),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10), // mt-2.5
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10, // w-2.5
                          height: 10, // h-2.5
                          decoration: const BoxDecoration(
                            color: DundaColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6), // gap-1.5
                        Flexible(
                          child: Text(
                            'Data Saver Mode (1.1 GB)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelSm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10, // w-2.5
                          height: 10, // h-2.5
                          decoration: const BoxDecoration(
                            color: DundaColors.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6), // gap-1.5
                        Text(
                          'Saved Songs (720 MB)',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12), // mt-space-md

          // Audio Stream Quality Pill Selector (#quality-selector)
          Text(
            'SOUND QUALITY',
            style: DundaTypography.labelMd(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8), // mb-2
          Row(
            children: [
              Expanded(
                child: _buildQualityTargetButton(
                  id: 'saver',
                  title: 'Data Saver',
                  subtitle: 'Uses Less Data',
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs
              Expanded(
                child: _buildQualityTargetButton(
                  id: 'balanced',
                  title: 'Balanced',
                  subtitle: 'Good Sound',
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _buildQualityTargetButton(
                  id: 'studio',
                  title: 'Best Sound',
                  subtitle: 'Clear HD',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // mt-space-md + pt-space-xs

          // Toggles List
          _buildDataGuardToggleRow(
            title: 'Weak Network Mode',
            subtitle:
                'Keeps music playing smoothly when signal is weak',
            value: _extremeLowBandwidthMode,
            onChanged: () {
              setState(() {
                _extremeLowBandwidthMode = !_extremeLowBandwidthMode;
              });
            },
          ),
          const SizedBox(height: 12), // space-y-space-md
          _buildDataGuardToggleRow(
            title: 'Download Over Wi-Fi Only',
            subtitle:
                'Only downloads songs when you are on Wi-Fi',
            value: _downloadOverWifiOnly,
            onChanged: () {
              setState(() {
                _downloadOverWifiOnly = !_downloadOverWifiOnly;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQualityTargetButton({
    required String id,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedQuality == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedQuality = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          vertical: 8, // py-2
          horizontal: 4, // px-1
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.primary.withValues(alpha: 0.15)
              : DundaColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: DundaTypography.labelSm(
                color: isSelected
                    ? DundaColors.primaryContainer
                    : DundaColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: DundaTypography.labelSm(
                color: (isSelected
                        ? DundaColors.primaryContainer
                        : DundaColors.onSurfaceVariant)
                    .withValues(alpha: 0.80),
                fontWeight: FontWeight.w400,
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataGuardToggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required VoidCallback onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 16), // pr-4
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurface,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          onTap: onChanged,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 48, // w-12
            height: 24, // h-6
            padding: const EdgeInsets.all(2), // p-0.5
            decoration: BoxDecoration(
              color: value
                  ? DundaColors.primaryContainer
                  : DundaColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              alignment:
                  value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20, // w-5
                height: 20, // h-5
                decoration: BoxDecoration(
                  color: DundaColors.onPrimaryContainer,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Section 5: LOCAL ARTIST TIPPING & COMMUNITY IMPACT
  Widget _buildArtistBoostImpactSection() {
    return Container(
      padding: const EdgeInsets.all(16), // p-space-lg
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // rounded-xl
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            DundaColors.surfaceContainer,
            DundaColors.surfaceContainerLow,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40, // w-10
                      height: 40, // h-10
                      decoration: BoxDecoration(
                        color: DundaColors.secondaryContainer
                            .withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.volunteer_activism_outlined,
                        size: 22,
                        color: DundaColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 8), // gap-space-sm
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Artist Boost Impact',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '100% direct artist mobile money payout',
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
              const SizedBox(width: 8),
              const Icon(
                Icons.favorite_border_rounded,
                size: 24,
                color: DundaColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 12), // mt-space-md

          // Overlapping Avatars & Tipped Total Box
          Container(
            padding: const EdgeInsets.all(12), // p-space-md
            decoration: BoxDecoration(
              color:
                  DundaColors.surfaceContainerHighest.withValues(alpha: 0.40),
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            child: Row(
              children: [
                // 3 Overlapping Avatars (-space-x-3)
                SizedBox(
                  width: 96, // 40 + 28 + 28
                  height: 40,
                  child: Stack(
                    children: [
                      for (int i = 0;
                          i < _tippedArtistsAvatarUrls.length;
                          i++)
                        Positioned(
                          left: i * 28.0,
                          child: Container(
                            width: 40, // w-10
                            height: 40, // h-10
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: DundaColors.surfaceContainer,
                                width: 2, // ring-2
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              _tippedArtistsAvatarUrls[i],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: DundaColors.surfaceContainerLowest,
                                child: const Icon(
                                  Icons.person,
                                  size: 18,
                                  color: DundaColors.secondary,
                                ),
                              ),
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
                        'K45 Tipped via MTN MoMo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Yo Maps, Chef 187 & Mag44',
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
          const SizedBox(height: 12), // mt-space-md

          // Footer Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                    children: [
                      const TextSpan(text: 'Platform commission: '),
                      TextSpan(
                        text: '0% (Waived)',
                        style: DundaTypography.bodySm(
                          color: DundaColors.primaryContainer,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View MoMo Slips',
                      style: DundaTypography.labelMd(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2), // gap-0.5
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: DundaColors.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section 6: HARDWARE, STORAGE & APP SETTINGS LIST (`Device & Preferences`)
  Widget _buildDeviceAndPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4), // px-1
          child: Text(
            'Device & Preferences',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8), // mb-space-sm
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const _ProfileSettingTile(
                icon: Icons.bluetooth_audio_rounded,
                title: 'Speaker & Car Radio',
                subtitle: 'Copperbelt Minibus Transmitter (88.5 MHz) Paired',
              ),
              const _ProfileSettingTile(
                icon: Icons.sd_card_outlined,
                title: 'Phone & SD Card Storage',
                subtitle: '1.4 GB / 8.0 GB Used on SD Card',
              ),
              const _ProfileSettingTile(
                icon: Icons.notifications_active_outlined,
                title: 'Notification Alerts',
                subtitle: 'Live station alerts & artist midnight drops',
              ),
              const _ProfileSettingTile(
                icon: Icons.translate_rounded,
                title: 'Language & Voice',
                subtitle: 'English & Chinyanja / Cibemba Dialects',
              ),
              _ProfileSettingTile(
                icon: Icons.chat_bubble_outline_rounded,
                iconBgColor:
                    DundaColors.primaryContainer.withValues(alpha: 0.20),
                iconColor: DundaColors.primaryContainer,
                title: 'WhatsApp Help',
                subtitle: '+260 96 000 DUNDA (Instant)',
                subtitleColor: DundaColors.primaryContainer,
                trailingIcon: Icons.open_in_new_rounded,
                trailingIconColor: DundaColors.primaryContainer,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section 7: LOGOUT / SWITCH USER
  Widget _buildLogoutFooterSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // pb-space-lg
      child: Column(
        children: [
          MouseRegion(
            onEnter: (_) => setState(() => _isLogoutHovered = true),
            onExit: (_) => setState(() => _isLogoutHovered = false),
            child: PressableScaleButton(
              pressedScale: 0.95,
              onTap: () {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (route) => false);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24, // px-6
                  vertical: 10, // py-2.5
                ),
                decoration: BoxDecoration(
                  color: _isLogoutHovered
                      ? DundaColors.surfaceContainerHigh
                      : DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: DundaColors.error,
                    ),
                    const SizedBox(width: 8), // gap-2
                    Flexible(
                      child: Text(
                        'Log Out of @chileshe_zed',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.labelMd(
                          color: DundaColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8), // mt-2
          Text(
            'Dunda Music App v2.4.1',
            textAlign: TextAlign.center,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Floating Mini Player (`<aside aria-label="Floating Mini Player"...>`)
  Widget _buildFloatingMiniPlayer() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        bottom: 4, // pb-space-xs
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512), // max-w-lg
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12), // rounded-xl
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pushNamed('/player');
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh
                        .withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.60),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Top 2px Progress Bar (w-2/5)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 2,
                        child: Container(
                          color: DundaColors.surfaceContainerHighest,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.4, // w-2/5
                            child: Container(
                              decoration: BoxDecoration(
                                color: DundaColors.primaryContainer,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00E676)
                                        .withValues(alpha: 0.80),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Mini Player Body
                      Padding(
                        padding: const EdgeInsets.all(4), // p-space-xs
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44, // w-11
                                      height: 44, // h-11
                                      decoration: BoxDecoration(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.white
                                                .withValues(alpha: 0.15),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.album_rounded,
                                        size: 24,
                                        color: DundaColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8), // gap-space-sm
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  _appState.currentTrack
                                                      .shortMiniPlayerTitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      DundaTypography.labelMd(
                                                    color:
                                                        DundaColors.onSurface,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6, // px-1.5
                                                  vertical: 2, // py-0.5
                                                ),
                                                decoration: BoxDecoration(
                                                  color: DundaColors
                                                      .surfaceContainerLowest,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  'HQ',
                                                  style:
                                                      DundaTypography.labelSm(
                                                    color: DundaColors.primary,
                                                    fontWeight: FontWeight.w700,
                                                  ).copyWith(fontSize: 9),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            _appState.currentTrack
                                                .genreStationSubtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DundaTypography.bodySm(
                                              color:
                                                  DundaColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Right Controls
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _ProfileHoverIconButton(
                                    icon: _isMiniPlayerFavorited
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 22,
                                    defaultColor: _isMiniPlayerFavorited
                                        ? DundaColors.secondary
                                        : DundaColors.onSurfaceVariant,
                                    hoverColor: DundaColors.secondary,
                                    onTap: () {
                                      _appState.toggleLikeCurrentTrack();
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                  PressableScaleButton(
                                    pressedScale: 0.95,
                                    onTap: () {
                                      _appState.togglePlayPause();
                                    },
                                    child: Container(
                                      width: 44, // w-11
                                      height: 44, // h-11
                                      decoration: BoxDecoration(
                                        color: DundaColors.primaryContainer,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF00E676)
                                                .withValues(alpha: 0.35),
                                            blurRadius: 16,
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        _isMiniPlayerPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 26,
                                        color: DundaColors.onPrimaryContainer,
                                      ),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fixed Bottom Navigation Bar (`Profile` tab highlighted per JS `initProfileTabHighlight`)
  Widget _buildBottomNavBar(double bottomPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.90),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.50),
                blurRadius: 12,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64, // h-16
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4), // px-space-xs
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ProfileBottomNavTab(
                    icon: Icons.radio_outlined,
                    label: 'Home',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                    },
                  ),
                  _ProfileBottomNavTab(
                    icon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/explore');
                    },
                  ),
                  _ProfileBottomNavTab(
                    icon: Icons.waves_rounded,
                    label: 'Library',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/library');
                    },
                  ),
                  _ProfileBottomNavTab(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Profile',
                    isActive: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileSettingTile extends StatefulWidget {
  final IconData icon;
  final Color? iconBgColor;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final IconData trailingIcon;
  final Color? trailingIconColor;

  const _ProfileSettingTile({
    required this.icon,
    this.iconBgColor,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.subtitleColor,
    this.trailingIcon = Icons.chevron_right_rounded,
    this.trailingIconColor,
  });

  @override
  State<_ProfileSettingTile> createState() => _ProfileSettingTileState();
}

class _ProfileSettingTileState extends State<_ProfileSettingTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed('/settings');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12), // p-space-md
          color: _isHovered
              ? DundaColors.surfaceContainer
              : DundaColors.surfaceContainerLow,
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
                        color: widget.iconBgColor ??
                            DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8), // rounded-lg
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        widget.icon,
                        size: 20,
                        color: widget.iconColor ??
                            (_isHovered
                                ? DundaColors.primary
                                : DundaColors.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 12), // gap-space-md
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: DundaTypography.bodyMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            widget.subtitle,
                            style: DundaTypography.bodySm(
                              color: widget.subtitleColor ??
                                  DundaColors.onSurfaceVariant,
                            ).copyWith(
                              fontWeight: widget.subtitleColor != null
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                widget.trailingIcon,
                size: 20,
                color: widget.trailingIconColor ?? DundaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color defaultColor;
  final Color hoverColor;
  final VoidCallback onTap;

  const _ProfileHoverIconButton({
    required this.icon,
    required this.size,
    required this.defaultColor,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  State<_ProfileHoverIconButton> createState() =>
      _ProfileHoverIconButtonState();
}

class _ProfileHoverIconButtonState extends State<_ProfileHoverIconButton> {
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
              color: _isHovered ? widget.hoverColor : widget.defaultColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileBottomNavTab extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ProfileBottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_ProfileBottomNavTab> createState() => _ProfileBottomNavTabState();
}

class _ProfileBottomNavTabState extends State<_ProfileBottomNavTab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isActive
        ? DundaColors.primaryContainer
        : (_isHovered ? DundaColors.onSurface : DundaColors.onSurfaceVariant);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 24,
                color: color,
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                style: DundaTypography.labelSm(
                  color: color,
                  fontWeight:
                      widget.isActive ? FontWeight.w600 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfilePulseWidget extends StatefulWidget {
  final Widget child;

  const _ProfilePulseWidget({required this.child});

  @override
  State<_ProfilePulseWidget> createState() => _ProfilePulseWidgetState();
}

class _ProfilePulseWidgetState extends State<_ProfilePulseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
      lowerBound: 0.4,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: widget.child,
    );
  }
}
