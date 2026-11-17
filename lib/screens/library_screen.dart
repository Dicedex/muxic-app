import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 6: Dunda — Offline Vault (Library) Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_tab code.
class DundaLibraryScreen extends StatefulWidget {
  const DundaLibraryScreen({super.key});

  @override
  State<DundaLibraryScreen> createState() => _DundaLibraryScreenState();
}

class _DundaLibraryScreenState extends State<DundaLibraryScreen> {
  final DundaStateController _appState = DundaStateController.instance;

  // Exact state for #zeroDataToggle JS micro-interaction
  bool get _isZeroDataActive => _appState.isZeroDataOfflineOnly;

  // Mini player state
  bool get _isMiniPlayerPlaying => _appState.isPlaying;
  bool get _isMiniPlayerFavorited => _appState.isCurrentTrackLiked;

  // Auto-Cache on Wi-Fi footer toggle state
  bool get _isAutoCacheEnabled => _appState.autoCacheOnWifi;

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

  // Hover states for interactive cards
  bool _isTopUpHovered = false;
  bool _isCommuteCardHovered = false;
  bool _isLikedVaultHovered = false;
  bool _isLikedPlayBtnHovered = false;
  bool _isZedHitsHovered = false;
  bool _isSundayGospelHovered = false;
  bool _isCopperbeltTapeHovered = false;
  bool _isAmapianoStashHovered = false;

  static const String _brandLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _profileAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const List<String> _commuteCollageUrls = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCX3sKwFT_RJerV9s56tlrus8hApvGFaLuI2pSuuY8Q7G3MOLMHyqra71iDpvvQj22MPOkyDrjpsH6T1-DFUW2XFC_kafPIQBhNRWg8skMEtwgQobWw2jx2CJNz4bvd5QtLGPZRWoFpz015LEtnUCveR0TtZhwU43gKrEg30v-x6iqPwdpyrbcDWJd3iJTF6o8i7OHasOX0j1R29UCwyG0m-qfZAjYyPGg2EL-3IXw',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuC5RBL7aJG0WB1KlN2TdPnAvM4tVdHp8SJ3NqAlvSh5WEcsZtaTj4f6qIWmcNEq1qdaRiM7iJGFngY5EtCvWFaPacx7bQf2BCgStFd35xr4PfnIClzXVnvQgTV26NPz8ioMyJnhpai1NUGjqkGcdF3xSk6CQlb9gOvMwEg7De0NkPw8tCBxJYNMNjY2hw9agqnxuYQm6nG6kd853c1TheAjZrrXeDHSUFY0clML8N8',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBy_fJWNyiBLFrG9TawC9916ndAy43wj_18ymHtUjHs7wVnU6WitDsfdfkqdhCCp8kLA5c_RCSEWksbHS4ad9edfwSqNWwoF3ezjB385mj_QzfaiN1lgK8D3l2ifYRmUcbMzQqkk9d2xCYOmSwyIvInrGqiYe_AHD9eBDUwEna_qtfsK9wOJva5Phfdv8CM48_SEoKfekblMxEE_apwMy7bSoEAzuheA7v0Tryz8xc',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCZ8Zn6OoKPn46cbVQ6yszKi-0ZC7NRBbUp0B-nOqsTBu4xzEpI4QreNUukCLJFvDNceJG8Wirvex3HBL1fZgSrvhOV6dGkgiOJD7gvBBEMpu2z9RimfCueNFNaAGKalU_GA9GA7V24G-OnQ7JU3g7QOGo2Iw90h2EV-6qMYg9HhXKc7KuaCG7PZDbEf7_V4XZKUj2BWKGkDacvzNY8eiwaiIZaYPDUVC19Pejvppo',
  ];

  static const String _zedHitsCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBvoQOT9tZCL7zTWWsnCPmYtPtjRw4JuEpjVhxhX3J6OStScOB3Tkpswj3FrEIpN5VH4wWPL466jjNkUCwFzbd7_t9-Lh6bczpHsSK0VHOoFmahyXcSwUI653sdbYmr1wS5KYxdpiLBtSHY61HnbZBxRbZkbFSpRE1YRMyMlTFPWOm4cZUqbvjuHiXoS3YzKAv0VEmdFv-459dnovaxJEfhZ4fref0DUDneupS-TuU';

  static const String _sundayGospelCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuC0y9MQCSR-W46A_wynoYHYY91JIoMfjqJJqWo-48N6Dwiilhvbl-a1Rnv761hC9lvqAfRc52p0v3lS11kiE3qvhUX83LS1UXaNag_lZ_268nyTjh0NfXKdENRriHG6qM6OD4XiwnhdOOctEfPyR4AEReyxIsWEaHXGlgT4vaL6Zl5o5I4IRtcTKY0FzYO6iiHPEWv_VaRHlAVbjNdS6HpfWn6QjZGfE7gYLt8llV8';

  static const String _amapianoStashCoverUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAa_GmxGa-caVOJ0hKjETQFJgdcjHNPya4LrbsSm8vbr8xabrYRUKNLrq-6U3BdNSyBcrFClq-ZAxwuEG4C7TdPsDcu89LR95uVTXicReTksCcF6dCBJg9LFBOyyBXIJbYPvkpWl0S9tbTQbyRR3RKd-1oViJPsEULpr9ga4TQtYlnDwt26O72C7uFeKUEcSp6NkCm2N58SkPRfX1Kf52E1k1CO0A8OUgFzZ_l6S0U';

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
                  left: 16, // px-gutter
                  right: 16,
                  bottom: 32, // pb-space-2xl
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Top Bar Actions & Header + Zero-Data Master Switch
                    _buildTopHeaderAndMasterSwitchSection(),
                    const SizedBox(height: 16), // space-y-space-lg

                    // 2. Filter Chips (Horizontal Scroll)
                    _buildFilterChipsSection(),
                    const SizedBox(height: 16), // space-y-space-lg

                    // 3. Active Offline Pass Banner
                    _buildActiveOfflinePassBanner(),
                    const SizedBox(height: 16), // space-y-space-lg

                    // 4. Pinned Smart Offline Playlists
                    _buildPinnedVaultStashSection(),
                    const SizedBox(height: 16), // space-y-space-lg

                    // 5. Custom Playlists & Folders (Offline Playlists)
                    _buildOfflinePlaylistsSection(),
                    const SizedBox(height: 16), // space-y-space-lg

                    // 6. Offline Cache Utility Footer Card
                    _buildOfflineCacheUtilityFooterCard(),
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
                          letterSpacing: -0.45, // tracking-tight
                        ),
                      ),
                    ],
                  ),

                  // Center: Explore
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
                      _LibraryHoverIconButton(
                        icon: Icons.offline_bolt_outlined,
                        size: 20,
                        defaultColor: DundaColors.onSurfaceVariant,
                        hoverColor: DundaColors.primary,
                        onTap: () {
                          _appState.toggleZeroDataOfflineOnly();
                        },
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

  /// Section 1: Top Bar Actions & Header + Master Switch: Zero-Data Mode
  Widget _buildTopHeaderAndMasterSwitchSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 4), // pt-space-xs
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Offline Vault Title + Search/Add Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Lock Clock Icon + Title & Subtitle
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40, // w-10
                      height: 40, // h-10
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12), // rounded-xl
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 1,
                          ),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.lock_clock_outlined,
                        size: 24,
                        color: DundaColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8), // gap-space-sm
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saved Music',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineLg(
                              color: DundaColors.onSurface,
                            ).copyWith(letterSpacing: -0.4),
                          ),
                          Row(
                            children: [
                              const _LibraryPulseWidget(
                                child: SizedBox(
                                  width: 8, // w-2
                                  height: 8, // h-2
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: DundaColors.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4), // gap-1
                              Flexible(
                                child: Text(
                                  'Saved on your phone or SD card',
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
              const SizedBox(width: 8),

              // Right: Search Vault + Create New Vault Playlist Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PressableScaleButton(
                    pressedScale: 0.95,
                    onTap: () {},
                    child: Container(
                      width: 40, // w-10
                      height: 40, // h-10
                      decoration: const BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  PressableScaleButton(
                    pressedScale: 0.95,
                    onTap: () {},
                    child: Container(
                      width: 40, // w-10
                      height: 40, // h-10
                      decoration: BoxDecoration(
                        color: DundaColors.primaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF00E676).withValues(alpha: 0.30),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add_rounded,
                        size: 22,
                        color: DundaColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12), // space-y-space-md

          // Master Switch: Zero-Data Mode Card
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), // rounded-xl
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  DundaColors.surfaceContainerHigh,
                  DundaColors.surfaceContainer,
                  DundaColors.surfaceContainerLow,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 12, // p-space-md
                    right: 12,
                    top: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left info
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2), // mt-0.5
                              child: Container(
                                padding: const EdgeInsets.all(8), // p-2
                                decoration: BoxDecoration(
                                  color: DundaColors.primaryContainer
                                      .withValues(alpha: 0.10),
                                  borderRadius:
                                      BorderRadius.circular(8), // rounded-lg
                                ),
                                child: const Icon(
                                  Icons.signal_wifi_off_rounded,
                                  size: 20,
                                  color: DundaColors.primaryContainer,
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
                                          'Downloaded Only',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DundaTypography.headlineMd(
                                            color: DundaColors.onSurface,
                                          ).copyWith(letterSpacing: -0.3),
                                        ),
                                      ),
                                      const SizedBox(width: 4), // gap-space-xs
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8, // px-2
                                          vertical: 2, // py-0.5
                                        ),
                                        decoration: BoxDecoration(
                                          color: DundaColors.primaryContainer
                                              .withValues(alpha: 0.20),
                                          borderRadius:
                                              BorderRadius.circular(9999),
                                        ),
                                        child: Text(
                                          'ZERO-DATA',
                                          style: DundaTypography.labelSm(
                                            color: DundaColors.primaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ).copyWith(fontSize: 10),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2), // mt-0.5
                                  Text(
                                    'Play your saved songs with zero airtime or mobile data',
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

                      // Tactile Toggle Switch (#zeroDataToggle)
                      GestureDetector(
                        onTap: () {
                          _appState.toggleZeroDataOfflineOnly();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          width: 56, // w-14
                          height: 32, // h-8
                          padding: const EdgeInsets.all(4), // p-1
                          decoration: BoxDecoration(
                            color: _isZeroDataActive
                                ? DundaColors.primaryContainer
                                : DundaColors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            alignment: _isZeroDataActive
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 24, // w-6
                              height: 24, // h-6
                              decoration: BoxDecoration(
                                color: _isZeroDataActive
                                    ? DundaColors.onPrimaryContainer
                                    : DundaColors.onSurfaceVariant,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: _isZeroDataActive
                                    ? DundaColors.primaryContainer
                                    : DundaColors.surface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12), // mt-space-md

                // Storage Meter Inline
                Container(
                  padding: const EdgeInsets.only(
                    left: 12, // px-space-md
                    right: 12,
                    top: 8, // pt-space-sm
                    bottom: 8, // pb-space-sm
                  ),
                  color: DundaColors.surfaceContainerLowest
                      .withValues(alpha: 0.60),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.sd_card_outlined,
                                  size: 14,
                                  color: DundaColors.primary,
                                ),
                                const SizedBox(width: 4), // gap-1
                                Flexible(
                                  child: Text(
                                    '1.4 GB / 8.0 GB Used (84 tracks)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushNamed('/settings');
                            },
                            child: Text(
                              'MANAGE SD',
                              style: DundaTypography.labelSm(
                                color: DundaColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6), // mb-1.5
                      Container(
                        height: 6, // h-1.5
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final w = constraints.maxWidth;
                            return Row(
                              children: [
                                Container(
                                  width: w * 0.175, // 17.5%
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: DundaColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                ),
                                Container(
                                  width: w * 0.06, // 6%
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: DundaColors.secondary,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                ),
                              ],
                            );
                          },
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

  /// Section 2: Filter Chips (Horizontal Scroll)
  Widget _buildFilterChipsSection() {
    return Transform.translate(
      offset: const Offset(-16, 0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: 16, // px-gutter
            vertical: 4, // py-1
          ),
          child: Row(
            children: [
              // Chip 1: Downloaded (84) (Active)
              Container(
                height: 32, // h-8
                padding: const EdgeInsets.symmetric(horizontal: 14), // px-3.5
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.25),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.offline_pin_outlined,
                      size: 14,
                      color: DundaColors.onPrimaryContainer,
                    ),
                    const SizedBox(width: 6), // gap-1.5
                    Text(
                      'Downloaded (84)',
                      style: DundaTypography.labelSm(
                        color: DundaColors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4), // gap-space-xs

              const _LibraryFilterChip(label: 'Playlists'),
              const SizedBox(width: 4),

              const _LibraryFilterChip(label: 'Liked Songs'),
              const SizedBox(width: 4),

              const _LibraryFilterChip(label: 'Artists'),
              const SizedBox(width: 4),

              const _LibraryFilterChip(
                label: 'FM Broadcast Tapes',
                leadingIcon: Icons.radio_outlined,
                leadingIconColor: DundaColors.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section 3: Active Offline Pass Banner
  Widget _buildActiveOfflinePassBanner() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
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
          // Ambient glow (-right-4 -bottom-4 w-28 h-28 bg-primary/5 blur-2xl)
          Positioned(
            right: -16,
            bottom: -16,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 112,
                height: 112,
                color: DundaColors.primary.withValues(alpha: 0.05),
                blurSigma: 20,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12), // p-space-md
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 44, // w-11
                        height: 44, // h-11
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.verified_outlined,
                          size: 24,
                          color: DundaColors.primary,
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
                                    '7-Day Offline Pass',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.headlineMd(
                                      color: DundaColors.onSurface,
                                    ).copyWith(letterSpacing: -0.3),
                                  ),
                                ),
                                const SizedBox(width: 4), // gap-space-xs
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6, // px-1.5
                                    vertical: 2, // py-0.5
                                  ),
                                  decoration: BoxDecoration(
                                    color: DundaColors.primary
                                        .withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'MTN MOMO',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(fontSize: 9),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Expires in 4 days • Auto-renew active',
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
                const SizedBox(width: 8), // gap-space-sm

                // TOP UP button
                MouseRegion(
                  onEnter: (_) => setState(() => _isTopUpHovered = true),
                  onExit: (_) => setState(() => _isTopUpHovered = false),
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/profile');
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 32, // h-8
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12), // px-3
                      decoration: BoxDecoration(
                        color: _isTopUpHovered
                            ? DundaColors.primary
                            : DundaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'TOP UP',
                            style: DundaTypography.labelSm(
                              color: _isTopUpHovered
                                  ? DundaColors.onPrimary
                                  : DundaColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4), // gap-1
                          Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: _isTopUpHovered
                                ? DundaColors.onPrimary
                                : DundaColors.primary,
                          ),
                        ],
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

  /// Section 4: Pinned Smart Offline Playlists (`Pinned Vault Stash`)
  Widget _buildPinnedVaultStashSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.pin_drop_outlined,
                    size: 20,
                    color: DundaColors.primary,
                  ),
                  const SizedBox(width: 6), // gap-1.5
                  Flexible(
                    child: Text(
                      'Pinned Offline',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(letterSpacing: -0.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Auto-Saved',
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8), // space-y-space-sm

        // Bento Collage Card 1: Auto-Commute Mix
        MouseRegion(
          onEnter: (_) => setState(() => _isCommuteCardHovered = true),
          onExit: (_) => setState(() => _isCommuteCardHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: _isCommuteCardHovered
                  ? DundaColors.surfaceContainerHigh
                  : DundaColors.surfaceContainer,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 12, // p-space-md
                    right: 12,
                    top: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2x2 Artwork Grid Collage (w-20 h-20 rounded-lg)
                      Container(
                        width: 80, // w-20
                        height: 80, // h-20
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Image.network(
                                      _commuteCollageUrls[0],
                                      fit: BoxFit.cover,
                                      height: double.infinity,
                                      errorBuilder: (_, __, ___) => Container(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Image.network(
                                      _commuteCollageUrls[1],
                                      fit: BoxFit.cover,
                                      height: double.infinity,
                                      errorBuilder: (_, __, ___) => Container(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Image.network(
                                      _commuteCollageUrls[2],
                                      fit: BoxFit.cover,
                                      height: double.infinity,
                                      errorBuilder: (_, __, ___) => Container(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Image.network(
                                      _commuteCollageUrls[3],
                                      fit: BoxFit.cover,
                                      height: double.infinity,
                                      errorBuilder: (_, __, ___) => Container(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12), // gap-space-md

                      // Right details (h-20 py-0.5 justify-between)
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 80),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 2), // py-0.5
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Auto-Commute Mix',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DundaTypography.headlineMd(
                                              color: DundaColors.onSurface,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.cloud_done_outlined,
                                          size: 18,
                                          color: DundaColors.primary,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '25 songs for Lusaka bus rides',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: DundaTypography.bodySm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),

                                // Metadata chips row
                                Wrap(
                                  spacing: 4,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '128 MB',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '•',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.outline,
                                      ),
                                    ),
                                    Text(
                                      'Saved on Wi-Fi',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      '•',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.outline,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6, // px-1.5
                                        vertical: 2, // py-0.5
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            DundaColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'DATA SAVER',
                                        style: DundaTypography.labelSm(
                                          color: DundaColors.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ).copyWith(fontSize: 9),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8), // gap-space-sm

                // Card Bottom Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, // px-space-md
                    vertical: 8, // py-space-sm
                  ),
                  color: DundaColors.surfaceContainerLowest
                      .withValues(alpha: 0.30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.sync_rounded,
                              size: 16,
                              color: DundaColors.primary,
                            ),
                            const SizedBox(width: 4), // gap-space-xs
                            Flexible(
                              child: Text(
                                'Last updated today, 07:15 AM',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressableScaleButton(
                        pressedScale: 0.95,
                        onTap: () {
                          Navigator.of(context).pushNamed('/player');
                        },
                        child: Container(
                          width: 32, // w-8
                          height: 32, // h-8
                          decoration: BoxDecoration(
                            color: DundaColors.primaryContainer,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 18,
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
        ),
        const SizedBox(height: 8), // space-y-space-sm

        // Bento Collage Card 2: Liked Songs Vault
        MouseRegion(
          onEnter: (_) => setState(() => _isLikedVaultHovered = true),
          onExit: (_) => setState(() => _isLikedVaultHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(12), // p-space-md
            decoration: BoxDecoration(
              color: _isLikedVaultHovered
                  ? DundaColors.surfaceContainerHigh
                  : DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12), // rounded-xl
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 8,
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
                        width: 56, // w-14
                        height: 56, // h-14
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              DundaColors.primaryContainer,
                              DundaColors.surfaceContainerLowest,
                            ],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 28,
                          color: DundaColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12), // gap-space-md
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Liked Songs',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.headlineMd(
                                      color: DundaColors.onSurface,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 6), // gap-1.5
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: DundaColors.primary,
                                ),
                              ],
                            ),
                            Text(
                              '142 tracks • 482 MB stored',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Updated 2h ago',
                              style: DundaTypography.labelSm(
                                color: DundaColors.onSurfaceVariant
                                    .withValues(alpha: 0.80),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                MouseRegion(
                  onEnter: (_) => setState(() => _isLikedPlayBtnHovered = true),
                  onExit: (_) => setState(() => _isLikedPlayBtnHovered = false),
                  child: PressableScaleButton(
                    pressedScale: 0.95,
                    onTap: () {
                      Navigator.of(context).pushNamed('/player');
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 36, // w-9
                      height: 36, // h-9
                      decoration: BoxDecoration(
                        color: _isLikedPlayBtnHovered
                            ? DundaColors.primaryContainer
                            : DundaColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 20,
                        color: _isLikedPlayBtnHovered
                            ? DundaColors.onPrimaryContainer
                            : DundaColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Section 5: Custom Playlists & Folders (`Offline Playlists`)
  Widget _buildOfflinePlaylistsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 4), // pt-space-xs
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Offline Playlists',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineMd(
                    color: DundaColors.onSurface,
                  ).copyWith(letterSpacing: -0.3),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: 32, // w-8
                  height: 32, // h-8
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.swap_vert_rounded,
                    size: 18,
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // space-y-space-sm

          // Item 1: Zed Hits 2025 Offline
          MouseRegion(
            onEnter: (_) => setState(() => _isZedHitsHovered = true),
            onExit: (_) => setState(() => _isZedHitsHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(8), // p-space-sm
              decoration: BoxDecoration(
                color: _isZedHitsHovered
                    ? DundaColors.surfaceContainerHigh
                    : DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12), // rounded-xl
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        // 48x48 Cover with downward arrow badge
                        SizedBox(
                          width: 48, // w-12
                          height: 48, // h-12
                          child: Stack(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(8), // rounded-lg
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  _zedHitsCoverUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.music_note_rounded,
                                    color: DundaColors.primary,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  width: 14, // w-3.5
                                  height: 14, // h-3.5
                                  decoration: const BoxDecoration(
                                    color: DundaColors.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 10,
                                    color: DundaColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Zed Hits 2025 Offline',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ),
                              ),
                              Text(
                                'Yo Maps, Chef 187, Dizmo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                              Wrap(
                                spacing: 6,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '18 tracks',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '•',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '64 MB',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '•',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    'Saved Offline',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primaryContainer,
                                      fontWeight: FontWeight.w600,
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
                  SizedBox(
                    width: 40, // w-10
                    height: 40, // h-10
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8), // space-y-space-sm

          // Item 2: Sunday Gospel & Uplift
          MouseRegion(
            onEnter: (_) => setState(() => _isSundayGospelHovered = true),
            onExit: (_) => setState(() => _isSundayGospelHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(8), // p-space-sm
              decoration: BoxDecoration(
                color: _isSundayGospelHovered
                    ? DundaColors.surfaceContainerHigh
                    : DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12), // rounded-xl
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48, // w-12
                          height: 48, // h-12
                          child: Stack(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(8), // rounded-lg
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  _sundayGospelCoverUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.music_note_rounded,
                                    color: DundaColors.primary,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  width: 14, // w-3.5
                                  height: 14, // h-3.5
                                  decoration: const BoxDecoration(
                                    color: DundaColors.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 10,
                                    color: DundaColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sunday Gospel & Uplift',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ),
                              ),
                              Text(
                                'Pompi, Ephraim, Mag44',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                              Wrap(
                                spacing: 6,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '12 tracks',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '•',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '41 MB',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '•',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    'Offline Ready',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.primaryContainer,
                                      fontWeight: FontWeight.w600,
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
                  SizedBox(
                    width: 40, // w-10
                    height: 40, // h-10
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8), // space-y-space-sm

          // Item 3: Copperbelt Drive Time (Radio Tape)
          MouseRegion(
            onEnter: (_) => setState(() => _isCopperbeltTapeHovered = true),
            onExit: (_) => setState(() => _isCopperbeltTapeHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(8), // p-space-sm
              decoration: BoxDecoration(
                color: _isCopperbeltTapeHovered
                    ? DundaColors.surfaceContainerHigh
                    : DundaColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12), // rounded-xl
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48, // w-12
                          height: 48, // h-12
                          child: Stack(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: DundaColors.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(8), // rounded-lg
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.mic_external_on_rounded,
                                  size: 26,
                                  color: DundaColors.secondary,
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  width: 14, // w-3.5
                                  height: 14, // h-3.5
                                  decoration: const BoxDecoration(
                                    color: DundaColors.secondaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'FM',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSecondary,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(fontSize: 7.5, letterSpacing: 0),
                                  ),
                                ),
                              ),
                            ],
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
                                      'Copperbelt Drive Time',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: DundaTypography.headlineMd(
                                        color: DundaColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6), // gap-1.5
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6, // px-1.5
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DundaColors.secondary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'TAPE',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.secondary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 9),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Recorded from 98.9 Hot FM • 4 studio clips',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    '54 mins',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6), // gap-1.5
                                  Text(
                                    '•',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '22 MB',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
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
                  SizedBox(
                    width: 40, // w-10
                    height: 40, // h-10
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8), // space-y-space-sm

          // Item 4: Amapiano Weekend Stash (Waiting Wi-Fi State)
          MouseRegion(
            onEnter: (_) => setState(() => _isAmapianoStashHovered = true),
            onExit: (_) => setState(() => _isAmapianoStashHovered = false),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _isAmapianoStashHovered ? 1.0 : 0.85,
              child: Container(
                padding: const EdgeInsets.all(8), // p-space-sm
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12), // rounded-xl
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 48, // w-12
                            height: 48, // h-12
                            child: Stack(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerLowest,
                                    borderRadius:
                                        BorderRadius.circular(8), // rounded-lg
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.network(
                                    _amapianoStashCoverUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.music_note_rounded,
                                      color: DundaColors.primary,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 4,
                                  right: 4,
                                  child: Container(
                                    width: 14, // w-3.5
                                    height: 14, // h-3.5
                                    decoration: const BoxDecoration(
                                      color: DundaColors.surfaceVariant,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.pause_rounded,
                                      size: 10,
                                      color: DundaColors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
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
                                        'Amapiano Weekend Stash',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DundaTypography.headlineMd(
                                          color: DundaColors.onSurface,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6), // gap-1.5
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4, // px-1
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: DundaColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'QUEUED',
                                        style: DundaTypography.labelSm(
                                          color: DundaColors.onSurfaceVariant,
                                        ).copyWith(fontSize: 9),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Kabza, Kelvin Momo, Tyler ICU',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: DundaColors.onSurfaceVariant,
                                  ),
                                ),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '34 tracks',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      '•',
                                      style: DundaTypography.labelSm(
                                        color: DundaColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.wifi_rounded,
                                          size: 12,
                                          color: DundaColors.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 2),
                                        Flexible(
                                          child: Text(
                                            'Paused for Wi-Fi',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DundaTypography.labelSm(
                                              color:
                                                  DundaColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PressableScaleButton(
                      pressedScale: 0.95,
                      onTap: () {},
                      child: Container(
                        height: 32, // h-8
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10, // px-2.5
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.download_rounded,
                              size: 14,
                              color: DundaColors.primary,
                            ),
                            const SizedBox(width: 4), // gap-1
                            Text(
                              'Use Data',
                              style: DundaTypography.labelSm(
                                color: DundaColors.primary,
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
        ],
      ),
    );
  }

  /// Section 6: Offline Cache Utility Footer Card
  Widget _buildOfflineCacheUtilityFooterCard() {
    return Container(
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12), // rounded-xl
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 40, // w-10
                  height: 40, // h-10
                  decoration: const BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 20,
                    color: DundaColors.primary,
                  ),
                ),
                const SizedBox(width: 8), // gap-space-sm
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Auto-Save on Wi-Fi',
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ),
                      ),
                      Text(
                        'Keep your top 20 weekly rotations saved',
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
          GestureDetector(
            onTap: () {
              _appState.toggleAutoCacheOnWifi();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 48, // w-12
              height: 24, // h-6
              padding: const EdgeInsets.all(2), // p-0.5
              decoration: BoxDecoration(
                color: _isAutoCacheEnabled
                    ? DundaColors.primaryContainer
                    : DundaColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                alignment: _isAutoCacheEnabled
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 20, // w-5
                  height: 20, // h-5
                  decoration: BoxDecoration(
                    color: _isAutoCacheEnabled
                        ? DundaColors.onPrimaryContainer
                        : DundaColors.onSurfaceVariant,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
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
                            // Left: Album Icon + Track Title & Station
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

                            // Right Controls: Favorite + Play/Pause
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _LibraryHoverIconButton(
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

  /// Fixed Bottom Navigation Bar (`<nav class="fixed bottom-0 w-full z-50...">`)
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
                  _LibraryBottomNavTab(
                    icon: Icons.radio_outlined,
                    label: 'Home',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                    },
                  ),
                  _LibraryBottomNavTab(
                    icon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/explore');
                    },
                  ),
                  _LibraryBottomNavTab(
                    icon: Icons.waves_rounded,
                    label: 'Library',
                    isActive: true,
                    onTap: () {},
                  ),
                  _LibraryBottomNavTab(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Profile',
                    isActive: false,
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/profile');
                    },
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

class _LibraryFilterChip extends StatefulWidget {
  final String label;
  final IconData? leadingIcon;
  final Color? leadingIconColor;

  const _LibraryFilterChip({
    required this.label,
    this.leadingIcon,
    this.leadingIconColor,
  });

  @override
  State<_LibraryFilterChip> createState() => _LibraryFilterChipState();
}

class _LibraryFilterChipState extends State<_LibraryFilterChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {},
        child: Container(
          height: 32, // h-8
          padding: const EdgeInsets.symmetric(horizontal: 12), // px-3
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(
                  widget.leadingIcon,
                  size: 14,
                  color: widget.leadingIconColor ?? DundaColors.secondary,
                ),
                const SizedBox(width: 4), // gap-1
              ],
              Text(
                widget.label,
                style: DundaTypography.labelSm(
                  color: _isHovered
                      ? DundaColors.onSurface
                      : DundaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryHoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color defaultColor;
  final Color hoverColor;
  final VoidCallback onTap;

  const _LibraryHoverIconButton({
    required this.icon,
    required this.size,
    required this.defaultColor,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  State<_LibraryHoverIconButton> createState() =>
      _LibraryHoverIconButtonState();
}

class _LibraryHoverIconButtonState extends State<_LibraryHoverIconButton> {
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

class _LibraryBottomNavTab extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _LibraryBottomNavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_LibraryBottomNavTab> createState() => _LibraryBottomNavTabState();
}

class _LibraryBottomNavTabState extends State<_LibraryBottomNavTab> {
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

class _LibraryPulseWidget extends StatefulWidget {
  final Widget child;

  const _LibraryPulseWidget({required this.child});

  @override
  State<_LibraryPulseWidget> createState() => _LibraryPulseWidgetState();
}

class _LibraryPulseWidgetState extends State<_LibraryPulseWidget>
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
