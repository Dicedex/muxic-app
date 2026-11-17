import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 8: Dunda — Artist Hub & Producer Profile (Yo Maps)
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaArtistProfileScreen extends StatefulWidget {
  const DundaArtistProfileScreen({super.key});

  @override
  State<DundaArtistProfileScreen> createState() =>
      _DundaArtistProfileScreenState();
}

class _DundaArtistProfileScreenState extends State<DundaArtistProfileScreen> {
  final DundaStateController _appState = DundaStateController.instance;

  // Interactive state matching toggleFollow() JS
  bool get _isFollowing => _appState.isArtistFollowed('Yo Maps');

  // Interactive state matching toggleMiniPlay() JS
  bool get _isMiniPlayerPlaying => _appState.isPlaying;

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

  static const String _brandLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _headerAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcQEtsCU-nmtuPdz4mo08Z8FshkqMtIlvEaIcBB1-h95q6ezfQY3XCNZxU7JAj_dffVOEAY2hs1cRaJRvqPbWQmkY0jIafii2KnD-tovMhamFHbq5fsFY4Zwyy_IK7MRZEWJZwYA1SXyaHU9S8GqvTRtD9IVPpvEiixLHV4ZieMa1gqNvN5UvXeNnt2eZXudxL-_1N6j-Lvnv-Mt7ltBvxoeGc5eOKV-56Fj9lsy4';

  static const String _heroStagePhotoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDNdJmwARs1-DM2CbZYUHm8OYI62rs90trjwL9PG3bnO31jP_FRj07feOQnCIiyYvBP_cJXSz22NhiK0HmNJzJJ1sToM1rKTEY2viigSQxlWtb-bJ5XhIJEP0BBuhmhSCXV5x5cBIbBGC2v-WU1sR2esHI350zBLqpGnI3qr1TBKb51LZ-5Ry1FydC0R5UquEQXzdNRoT6f37VeiwMi6QbpzncJLHYo6mhEYBbhqzM';

  static const String _komandoDeluxeArtUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCzZ_4Pq7L3RtArCkTHSCzZucw-HYMh1NRB3BLrplponCixFQOICDC1C-3FHmUv9wvolIknhqnDnpbmqMbX_2T_H8r7J4FaSc8YkXqhYtNcGRd2ry5jnI_hRC-aBURWzIHwtDplA9dg7WEjTDesrwxQIKjq4VUpKxo9xFnUObywZSLk3lUQnLEWmev_r_Zmqe5nZQpt4DF0K3kM1lXELye4rO4s6yWg2HVNF7Huv0U';

  static const String _miniPlayerArtUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuACHSwOIx7oHAJ11_cVpXbKDt0lW8E0RhlAKpuMQsg2ZuKyb4aImsd_I9spSubyCPbU55TqRLBVPOMeX-A3LXyROEcAI0s0v0Xq1CIx3TRlg5ZdpY0FbwlkUPHVVAWjeIeMQ9QMLZIbHycb5F5o8Inh4MSVv0XwZS4YfDBDUxA8tjuGb3h268WMWB2cRuGW7q-ISdNWVFWsi86a_reoFAmHllNQTwIBjODX7MqzLYY';

  static const List<_ArtistTrackData> _popularTracks = [
    _ArtistTrackData(
      rank: '1',
      isRankPrimary: true,
      title: 'Aweah (Acoustic VIP)',
      streams: '4.8M',
      isStreamsPrimary: true,
      producer: 'Prod. Mr Stash',
      isProducerSecondary: false,
      hasPrimaryTintOverlay: true,
      hasHqBadge: true,
      hasDownloadedIcon: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBnqfKXU64t2kFCqNvYtSt1K57Z5-71Pm44PkG-R3hiAwTrkZ0PepcBOZYqphaE53DNs53rEgwldyS_FMSUagRL48HZjGXLtGbbcmvsANSOgBm6KUuqqpodJMINZRh6ywPaVju2C4XP7yUkZtvksoSV4qkg2eBKmry1kPtBdWxikDSxUdH2NWrpFNig4Ek23WhIrT6Ux73ZIXo5ULbW2Xrbjd_ACju9ndaYujtPP7I',
    ),
    _ArtistTrackData(
      rank: '2',
      isRankPrimary: false,
      title: 'Ba Yubu (feat. Chef 187)',
      streams: '3.9M',
      isStreamsPrimary: false,
      producer: 'Prod. Yo Maps',
      isProducerSecondary: true,
      hasPrimaryTintOverlay: false,
      hasHqBadge: false,
      hasDownloadedIcon: true,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCVex6tlkhP-qf1YCPXpK7Sy9Q5HuymMNWYNYCTJCxtAy4tXZOUkA7B_nBLOLzVnhpCCgocOirpDe4KzE0v6jrxBo7wlKdexDkUlTFvQy_4v6UDM4j4wOis7b-lUPL-NCmIs3lmYcwrgF-2xFeNoTn1s9NkGBVGXlFE0BCVg8fp5wQwYKQ1ygGQcePWBewGPIUE79UF3GbXy8V4lw35mE59kHAqD69FTWajy81MpT0',
    ),
    _ArtistTrackData(
      rank: '3',
      isRankPrimary: false,
      title: 'Blessings',
      streams: '3.1M',
      isStreamsPrimary: false,
      producer: 'Prod. Mag44',
      isProducerSecondary: false,
      hasPrimaryTintOverlay: false,
      hasHqBadge: false,
      hasDownloadedIcon: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuATPQGQGKD3wd2SrDczZveQ9oNmJVX_ErDLJFbvnzicerZLEE4UzJZvvRqfBoDWUzi-u9VK-IJYoTLlJ2JKLbIZPhvoTrSLkTUpZN6s4XA-verGcxxZvhpd_Xp6pCQPjjizlw68L1S1kKiB-zqltOG1cgA9KbpKv3CljBZR-Z2TJwf-nMlZ-9euR0uoc-nhV6wn3VZtXZU2fY14n25ttK6lebl1zb6uTI0nTW0efK0',
    ),
    _ArtistTrackData(
      rank: '4',
      isRankPrimary: false,
      title: 'Mr Romantic',
      streams: '2.8M',
      isStreamsPrimary: false,
      producer: 'Prod. Mr Stash',
      isProducerSecondary: false,
      hasPrimaryTintOverlay: false,
      hasHqBadge: false,
      hasDownloadedIcon: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAO0eETtqUBdrhAT140U-8QyYCl7B-TPdNBIIbXlxct9i48tkCu4UU4dCltedEOj6bI1CBanQZV65XusRW8keMWwU0PXmaccAPOULoyrj_VM2A3nPXSZmDkc7Hg72eSfBphcknBCbwjuw3tgL-KSmeS3O2aSuDLQ0dvLKdnhGHOtbv2yyax4_uuEhIqOmo8Xq5S-Ngygw-u1lC-cZQuoQm9ISh1twtm9tR7CRV4QXI',
    ),
    _ArtistTrackData(
      rank: '5',
      isRankPrimary: false,
      title: 'Single',
      streams: '2.4M',
      isStreamsPrimary: false,
      producer: 'Prod. C-Barks',
      isProducerSecondary: false,
      hasPrimaryTintOverlay: false,
      hasHqBadge: false,
      hasDownloadedIcon: false,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDErBhIv42jb6yUwxlwrOY3LZGzUmw0tlAFWRY5LoNX9l48-81QKJJQn68U_aMf7BqBgLQ5lWn7_k4rPETmqXI8nsqeP5bLpfCjtVBqIyiYOYLiWk91AFiqxGfnXHlH6yqAyNvQxfD-INhreRTpzZqaCVEurmjGsHg_frsj8p_giujaZ-hlZMD6X4EVsKp-zhkHlwXUyth108G5s6URgkOWZ0OQOUCPPSsUtAnHNHM',
    ),
  ];

  static const List<_ProducedBeatData> _producedBeats = [
    _ProducedBeatData(
      badgeIcon: Icons.piano_rounded,
      badgeLabel: 'Beat & Master',
      title: 'Fwedede',
      artist: 'Dizmo feat. Jae Cash',
      credit: 'Prod. by Yo Maps',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBbzKn6r1h8a-hkZJ1yyrhx7eiSQdQzbqcTEfpwEz_GsL1_pEUzNfx9if_mXvRaZwWGnrvVX58ofsKjJYFo9TO9BcR5hVD-1L1dgMjW-sHZomWK7UNYsDvFFj5AJogGlIJJHr8T5CZk_z_Vpsm-nR_ciT_LWGs_n7PdkP1PZmPJCCmjI7UN9e7qqHdm58P3_4e7zMeHj8G6HIFyfej2n2ALBOR03lE3O0tuHZDkzpE',
    ),
    _ProducedBeatData(
      badgeIcon: Icons.tune_rounded,
      badgeLabel: 'Co-Produced',
      title: 'Never Fold',
      artist: 'Slapdee',
      credit: 'Sound Design by Yo Maps',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC151WSpM9VQDPI8iWb2pmFXbbcoGV4hKdAb-m81aoXovvMJWVrQfBf_oI5dGUTjKbKST8TyrZfCq_7S6Xpvt8oeHWHNDmcwZrMa7OckqxogARsMmem4M53iZq40AavCfp_AMArys-Vr9ieqx4zUXRUIP2W5i0c-9r_81xF2XnTjt8BRm9XKYzKhpcKMcFJ89T9oSVBdMO3Wg-pkOZRh2pTGANxam854UBvo3x1Cxk',
    ),
    _ProducedBeatData(
      badgeIcon: Icons.mic_external_on_rounded,
      badgeLabel: 'Vocal Arrange',
      title: 'Amalango',
      artist: 'Towela Kaira',
      credit: 'Arranged by Yo Maps',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDj1RcND1Vhfu1mc6YnCXYgMQ6zXDh4JB6iABOAIeuzQL9Gwwwr8MGk01h8QZpgOtcJa-WuS54QRijCPhcZ0fA1ITsq1NpdzqKEetWtnqLdYlcHh9QDs93GxiikyD6EDit78BvH9C5bEKeFOEILW2gNVbl3f16_kcyEN8RFL0K5IPqZZjOv9G8uNy8-ttC4TFPYr3GLQLhfj5ZzBzPecDujH-AmmUAtZPp7U4_xDH8',
    ),
  ];

  void _toggleFollow() {
    _appState.toggleFollowArtist('Yo Maps');
  }

  void _triggerMoMoTip() {
    _appState.sendArtistMoMoTip(10);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: DundaColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text(
          "Dunda MoMo Tipping: Send instant MTN / Airtel Money directly to Yo Maps' Verified Creator Wallet.",
          style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: DundaTypography.labelMd(
                color: DundaColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _bookFestivalTicket() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: DundaColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text(
          'Opening MoMo Checkout: Zambia Unite Festival (VIP & General Entry).',
          style: DundaTypography.bodyMd(color: DundaColors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: DundaTypography.labelMd(
                color: DundaColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleMiniPlay() {
    _appState.togglePlayPause();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          // Main Scrollable Content (pt-16 pb-safe + inner pb-28)
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPadding + 64, // pt-16
                bottom: bottomPadding + 112, // pb-28
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. HERO SECTION WITH DYNAMIC ARTIST BANNER
                  _buildHeroArtistBannerSection(),

                  // 2. SPOTLIGHT / PINNED EXCLUSIVE RELEASE
                  const SizedBox(height: 24), // mt-space-xl
                  _buildSpotlightReleaseSection(),

                  // 3. POPULAR TRACKS (TOP 5 HITS)
                  const SizedBox(height: 24), // mt-space-xl
                  _buildPopularTracksSection(),

                  // 4. DISCOGRAPHY TABS
                  const SizedBox(height: 24), // mt-space-xl
                  _buildDiscographyTabsSection(),

                  // 5. PRODUCED BEATS & SOUND LAB (PRODUCER CREDITS)
                  const SizedBox(height: 24), // mt-space-xl
                  _buildProducedBeatsLabSection(),

                  // 6. LIVE CONCERT TOUR CARD
                  const SizedBox(height: 24), // mt-space-xl
                  _buildUpcomingTourSection(),

                  // 7. ARTIST BIO & COMMUNITY GEAR
                  const SizedBox(height: 24), // mt-space-xl
                  _buildArtistBioSection(),
                ],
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

          // Persistent Floating Mini-Player (fixed bottom-3 left-4 right-4 z-40)
          Positioned(
            left: 16, // left-4
            right: 16, // right-4
            bottom: bottomPadding + 12, // bottom-3
            child: _buildFloatingMiniPlayer(),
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
                  // Left: Go Back + Dunda Brand Logo
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ArtistHoverIconButton(
                        icon: Icons.arrow_back_rounded,
                        size: 24,
                        defaultColor: DundaColors.onSurfaceVariant,
                        hoverColor: DundaColors.onSurface,
                        onTap: () {
                          Navigator.of(context).maybePop();
                        },
                      ),
                      const SizedBox(width: 4), // ml-space-xs
                      Image.network(
                        _brandLogoUrl,
                        height: 28, // h-7
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.graphic_eq_rounded,
                          color: DundaColors.primaryContainer,
                          size: 24,
                        ),
                      ),
                    ],
                  ),

                  // Center: Now Playing Studio
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4, // px-space-xs
                      ),
                      child: Text(
                        'Now Playing Studio',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.45,
                        ),
                      ),
                    ),
                  ),

                  // Right: More Options + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ArtistHoverIconButton(
                        icon: Icons.more_vert_rounded,
                        size: 22,
                        defaultColor: DundaColors.onSurfaceVariant,
                        hoverColor: DundaColors.onSurface,
                        onTap: () {},
                      ),
                      const SizedBox(width: 4), // gap-space-xs
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed('/profile');
                        },
                        child: Container(
                          width: 32, // w-8
                          height: 32, // h-8
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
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

  /// Section 1: HERO SECTION WITH DYNAMIC ARTIST BANNER
  Widget _buildHeroArtistBannerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Stage Photography + Overlapping Header Card
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Artist Stage Photography (h-80 = 320px)
            SizedBox(
              height: 320, // h-80
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: DundaColors.surfaceContainerLowest,
                    child: Image.network(
                      _heroStagePhotoUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => Container(
                        color: DundaColors.surfaceContainerLowest,
                      ),
                    ),
                  ),
                  // Bottom-to-top gradient (from-background via-background/60 to-transparent)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          DundaColors.background,
                          DundaColors.background.withValues(alpha: 0.60),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Top-to-bottom gradient (from-background/40 via-transparent to-transparent)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          DundaColors.background.withValues(alpha: 0.40),
                          Colors.transparent,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Artist Identification Header Card (-mt-24 = -96px overlap)
            Padding(
              padding: const EdgeInsets.only(
                top: 224, // 320 - 96 (-mt-24)
                left: 16, // px-gutter
                right: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verified Tag & Artist Title
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9999),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10, // px-2.5
                          vertical: 4, // py-1
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHigh
                              .withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: DundaColors.primary,
                            ),
                            const SizedBox(width: 6), // gap-1.5
                            Flexible(
                              child: Text(
                                'VERIFIED ARTIST & MASTER PRODUCER',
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
                    ),
                  ),
                  const SizedBox(height: 4), // gap-space-xs
                  Text(
                    'Yo Maps',
                    style: DundaTypography.displayLgMobile(
                      color: DundaColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 4), // gap-space-xs
                  Text(
                    "Elton Mulenga • Zambia's #1 Streamed Icon",
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12), // gap-space-md

                  // Quick Metrics Pills
                  Wrap(
                    spacing: 4, // gap-space-xs
                    runSpacing: 4,
                    children: [
                      _buildMetricPill(
                        icon: Icons.headphones_rounded,
                        iconColor: DundaColors.primary,
                        label: '1.4M Monthly',
                        textColor: DundaColors.onSurface,
                      ),
                      _buildMetricPill(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: DundaColors.secondaryContainer,
                        label: '#1 Dunda Top 50',
                        textColor: DundaColors.onSurface,
                      ),
                      _buildMetricPill(
                        icon: Icons.album_rounded,
                        iconColor: DundaColors.onSurfaceVariant,
                        label: 'Olaroid / Kalandanya',
                        textColor: DundaColors.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16), // gap-space-md + pt-space-xs

                  // Hero Actions Row: Follow, Shuffle, MoMo Tip, Share
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Follow Button (#followBtn)
                      PressableScaleButton(
                        pressedScale: 0.95,
                        onTap: _toggleFollow,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 48, // h-12
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                            decoration: BoxDecoration(
                              color: _isFollowing
                                  ? DundaColors.surfaceContainerHigh
                                  : DundaColors.primaryContainer,
                              borderRadius: BorderRadius.circular(9999),
                              boxShadow: _isFollowing
                                  ? [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.15),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: const Color(0xFF00E676)
                                            .withValues(alpha: 0.30),
                                        blurRadius: 20,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: 20,
                                  color: _isFollowing
                                      ? DundaColors.primary
                                      : DundaColors.onPrimaryContainer,
                                ),
                                const SizedBox(width: 6), // gap-1.5
                                Flexible(
                                  child: Text(
                                    _isFollowing
                                        ? 'Following (1.2M)'
                                        : 'Follow (1.2M)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.labelMd(
                                      color: _isFollowing
                                          ? DundaColors.primary
                                          : DundaColors.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Shuffle Play Button
                      PressableScaleButton(
                        pressedScale: 0.90,
                        onTap: () {
                          Navigator.of(context).pushNamed('/player');
                        },
                        child: Container(
                          width: 48, // w-12
                          height: 48, // h-12
                          decoration: BoxDecoration(
                            color: DundaColors.surfaceContainerHigh,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.30),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.shuffle_rounded,
                            size: 24,
                            color: DundaColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm

                      // MoMo Tip Quick Pill (triggerMoMoTip())
                      PressableScaleButton(
                        pressedScale: 0.95,
                        onTap: _triggerMoMoTip,
                        child: Container(
                          height: 48, // h-12
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14, // px-3.5
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.volunteer_activism_outlined,
                                size: 18,
                                color: DundaColors.onSecondaryContainer,
                              ),
                              const SizedBox(width: 6), // gap-1.5
                              Text(
                                'Tip MoMo',
                                style: DundaTypography.labelMd(
                                  color: DundaColors.onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // gap-space-sm

                      // Share Button
                      PressableScaleButton(
                        pressedScale: 0.90,
                        onTap: () {},
                        child: Container(
                          width: 48, // w-12
                          height: 48, // h-12
                          decoration: const BoxDecoration(
                            color: DundaColors.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.share_outlined,
                            size: 22,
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
      ],
    );
  }

  Widget _buildMetricPill({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10, // px-2.5
        vertical: 4, // py-1
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
          const SizedBox(width: 4), // gap-1
          Text(
            label,
            style: DundaTypography.labelSm(
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Section 2: SPOTLIGHT / PINNED EXCLUSIVE RELEASE
  Widget _buildSpotlightReleaseSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'SPOTLIGHT RELEASE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.labelSm(
                    color: DundaColors.onSurfaceVariant,
                    letterSpacing: 1.0, // tracking-widest
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, // px-2
                  vertical: 2, // py-0.5
                ),
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'NEW DROP',
                  style: DundaTypography.labelSm(
                    color: DundaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // gap-space-sm

          // Spotlight Card
          Container(
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12), // rounded-xl
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Glow Underlay (-right-8 -bottom-8 w-36 h-36 bg-primary-container/10 blur-2xl)
                Positioned(
                  right: -32,
                  bottom: -32,
                  child: IgnorePointer(
                    child: AmbientGlowOrb(
                      width: 144,
                      height: 144,
                      color:
                          DundaColors.primaryContainer.withValues(alpha: 0.10),
                      blurSigma: 20,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16), // p-space-lg
                  child: Row(
                    children: [
                      // Release Artwork (w-20 h-20 rounded-lg)
                      Container(
                        width: 80, // w-20
                        height: 80, // h-20
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              _komandoDeluxeArtUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.album_rounded,
                                color: DundaColors.primary,
                              ),
                            ),
                            Container(
                              color: Colors.black.withValues(alpha: 0.25),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.play_circle_outline_rounded,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12), // gap-space-md

                      // Release Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Komando (Deluxe Live)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.headlineMd(
                                color: DundaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4), // gap-1
                            Text(
                              '14 Songs • Best Sound',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DundaTypography.bodySm(
                                color: DundaColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6), // mt-1
                            Wrap(
                              spacing: 4, // gap-space-xs
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6, // px-1.5
                                    vertical: 2, // py-0.5
                                  ),
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.offline_pin_outlined,
                                        size: 12,
                                        color: DundaColors.primary,
                                      ),
                                      const SizedBox(width: 4), // gap-1
                                      Flexible(
                                        child: Text(
                                          'Saved Offline',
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6, // px-1.5
                                    vertical: 2, // py-0.5
                                  ),
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Studio Mix',
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12), // gap-space-md

                      // Fast Action Play
                      PressableScaleButton(
                        pressedScale: 0.90,
                        onTap: () {
                          Navigator.of(context).pushNamed('/player');
                        },
                        child: Container(
                          width: 40, // w-10
                          height: 40, // h-10
                          decoration: const BoxDecoration(
                            color: DundaColors.primary,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 22,
                            color: DundaColors.onPrimary,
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
    );
  }

  /// Section 3: POPULAR TRACKS (TOP 5 HITS)
  Widget _buildPopularTracksSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Popular Tracks',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineLg(
                    color: DundaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'See All 42',
                  style: DundaTypography.labelMd(
                    color: DundaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // gap-space-md
          for (int i = 0; i < _popularTracks.length; i++) ...[
            if (i > 0) const SizedBox(height: 4), // gap-space-xs
            _ArtistTrackRowItem(
              track: _popularTracks[i],
              onTap: () {
                Navigator.of(context).pushNamed('/player');
              },
            ),
          ],
        ],
      ),
    );
  }

  /// Section 4: DISCOGRAPHY TABS
  Widget _buildDiscographyTabsSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(
        left: 16, // px-gutter
        right: 16,
        bottom: 4, // pb-1
      ),
      child: Row(
        children: [
          // Active tab: All (24)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14, // px-3.5
              vertical: 6, // py-1.5
            ),
            decoration: BoxDecoration(
              color: DundaColors.primaryContainer,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              'All (24)',
              style: DundaTypography.labelSm(
                color: DundaColors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 4), // gap-space-xs

          const _DiscographyTabPill(label: 'Singles & EPs'),
          const SizedBox(width: 4),

          const _DiscographyTabPill(label: 'Albums (3)'),
          const SizedBox(width: 4),

          const _DiscographyTabPill(
            label: 'Produced by Yo Maps (18)',
            leadingIcon: Icons.tune_rounded,
            defaultTextColor: DundaColors.secondary,
          ),
          const SizedBox(width: 4),

          const _DiscographyTabPill(label: 'Features'),
        ],
      ),
    );
  }

  /// Section 5: PRODUCED BEATS & SOUND LAB (PRODUCER CREDITS)
  Widget _buildProducedBeatsLabSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      Icons.graphic_eq_rounded,
                      size: 22,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 8), // gap-2
                    Flexible(
                      child: Text(
                        'Beats He Produced',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineLg(
                          color: DundaColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'YO MAPS SIGNATURE',
                style: DundaTypography.labelSm(
                  color: DundaColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12), // gap-space-md

        // Horizontal Carousel of Beats for Other Artists
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(
            left: 16, // px-gutter
            right: 16,
            bottom: 8, // pb-2
          ),
          child: Row(
            children: [
              for (int i = 0; i < _producedBeats.length; i++) ...[
                if (i > 0) const SizedBox(width: 12), // gap-space-md
                _buildProducedBeatCard(_producedBeats[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProducedBeatCard(_ProducedBeatData beat) {
    return Container(
      width: 224, // w-56
      padding: const EdgeInsets.all(12), // p-space-md
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12), // rounded-xl
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Artwork (h-32 = 128px)
          Container(
            height: 128, // h-32
            width: double.infinity,
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8), // rounded-lg
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  beat.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.music_note_rounded,
                    color: DundaColors.secondary,
                  ),
                ),
                Positioned(
                  top: 8, // top-2
                  left: 8, // left-2
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, // px-2
                      vertical: 2, // py-0.5
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerLowest
                          .withValues(alpha: 0.80),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          beat.badgeIcon,
                          size: 12,
                          color: DundaColors.secondary,
                        ),
                        const SizedBox(width: 4), // gap-1
                        Text(
                          beat.badgeLabel,
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-space-sm
          Text(
            beat.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.titleSm(
              color: DundaColors.onSurface,
            ),
          ),
          Text(
            beat.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.bodySm(
              color: DundaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4), // mt-1
          Text(
            beat.credit,
            style: DundaTypography.labelSm(
              color: DundaColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Section 6: LIVE CONCERT TOUR CARD
  Widget _buildUpcomingTourSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Upcoming Tour & Live',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.headlineLg(
                    color: DundaColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'STADIUM TOUR',
                style: DundaTypography.labelSm(
                  color: DundaColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // gap-space-md

          // Ticket Banner Card
          Container(
            padding: const EdgeInsets.all(16), // p-space-lg
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12), // rounded-xl
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, // px-2
                              vertical: 2, // py-0.5
                            ),
                            decoration: BoxDecoration(
                              color: DundaColors.secondaryContainer
                                  .withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 14,
                                  color: DundaColors.secondary,
                                ),
                                const SizedBox(width: 4), // gap-1
                                Flexible(
                                  child: Text(
                                    'Zambia Unite Festival',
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
                          const SizedBox(height: 4), // gap-1
                          Text(
                            'Yo Maps Live in Lusaka',
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'K100',
                          style: DundaTypography.labelFreq(
                            color: DundaColors.primary,
                          ),
                        ),
                        Text(
                          'Early Bird',
                          style: DundaTypography.labelSm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12), // gap-space-md

                // Date & Location
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                      color: DundaColors.primary,
                    ),
                    const SizedBox(width: 8), // gap-2
                    Expanded(
                      child: Text(
                        'Saturday, 12 April 2025 • 18:00 CAT',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // gap-1
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: DundaColors.secondary,
                    ),
                    const SizedBox(width: 8), // gap-2
                    Expanded(
                      child: Text(
                        'National Heroes Stadium, Lusaka',
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12), // gap-space-md

                // Mobile Money Quick Pay Row
                Container(
                  padding: const EdgeInsets.all(8), // p-space-sm
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 20,
                              color: DundaColors.secondaryContainer,
                            ),
                            const SizedBox(width: 8), // gap-2
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pay Fast with MoMo',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DundaTypography.labelSm(
                                      color: DundaColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'MTN & Airtel Zambia Zero-Fee',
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
                      Text(
                        'VIP K250',
                        style: DundaTypography.labelSm(
                          color: DundaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12), // gap-space-md

                // Action Button (bookFestivalTicket())
                PressableScaleButton(
                  pressedScale: 0.95,
                  onTap: _bookFestivalTicket,
                  child: Container(
                    height: 48, // h-12
                    decoration: BoxDecoration(
                      color: DundaColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_bag_outlined,
                          size: 20,
                          color: DundaColors.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8), // gap-2
                        Flexible(
                          child: Text(
                            'Get Tickets via MoMo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.labelMd(
                              color: DundaColors.onSecondaryContainer,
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
        ],
      ),
    );
  }

  /// Section 7: ARTIST BIO & COMMUNITY GEAR
  Widget _buildArtistBioSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // px-gutter
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'About Yo Maps',
            style: DundaTypography.headlineLg(
              color: DundaColors.onSurface,
            ),
          ),
          const SizedBox(height: 12), // gap-space-md
          Container(
            padding: const EdgeInsets.all(16), // p-space-lg
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12), // rounded-xl
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Born Elton Mulenga in Kasama, Yo Maps is a popular Zambian singer, songwriter, and producer. Known for hit songs across Afro-pop and Kalindula, his music is loved across Lusaka and all of Africa.',
                  style: DundaTypography.bodyMd(
                    color: DundaColors.onSurfaceVariant,
                  ).copyWith(height: 1.625), // leading-relaxed
                ),
                const SizedBox(height: 16), // gap-space-md + pt-1

                // Gear & Setup Tag Badges
                Wrap(
                  spacing: 8, // gap-2
                  runSpacing: 8,
                  children: [
                    _buildGearTagBadge(
                      icon: Icons.settings_voice_rounded,
                      iconColor: DundaColors.primary,
                      label: 'Beat Making',
                    ),
                    _buildGearTagBadge(
                      icon: Icons.piano_rounded,
                      iconColor: DundaColors.secondary,
                      label: 'Studio Keys',
                    ),
                    _buildGearTagBadge(
                      icon: Icons.apartment_rounded,
                      iconColor: DundaColors.primary,
                      label: 'Lusaka Studio',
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

  Widget _buildGearTagBadge({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10, // px-2.5
        vertical: 4, // py-1
      ),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6), // rounded-md
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
          const SizedBox(width: 4), // gap-1
          Text(
            label,
            style: DundaTypography.labelSm(
              color: DundaColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  /// Persistent Floating Mini-Player (`<div class="fixed bottom-3 left-4 right-4 z-40 max-w-md mx-auto">`)
  Widget _buildFloatingMiniPlayer() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448), // max-w-md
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
                    // Flush 2px Top Audio Progress Bar (w-2/5)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 2, // h-0.5
                      child: Container(
                        color: DundaColors.surfaceContainerHighest,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 0.4, // w-2/5
                          child: Container(
                            color: DundaColors.primaryContainer,
                          ),
                        ),
                      ),
                    ),

                    // Mini Player Body (p-2.5 = 10px)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Track Thumbnail & Title
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 44, // w-11
                                  height: 44, // h-11
                                  decoration: BoxDecoration(
                                    color: DundaColors.surfaceContainerLowest,
                                    borderRadius:
                                        BorderRadius.circular(8), // rounded-lg
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.network(
                                        _miniPlayerArtUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.album_rounded,
                                          color: DundaColors.primary,
                                        ),
                                      ),
                                      _ArtistPulseOverlay(
                                        color: DundaColors.primary
                                            .withValues(alpha: 0.20),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8), // gap-space-sm
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _appState.currentTrack.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DundaTypography.titleSm(
                                          color: DundaColors.onSurface,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const PingDot(
                                            size: 6, // w-1.5 h-1.5
                                            color: DundaColors.primary,
                                          ),
                                          const SizedBox(width: 4), // gap-1
                                          Flexible(
                                            child: Text(
                                              '${_appState.currentTrack.artist} • Now Playing',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: DundaTypography.bodySm(
                                                color: DundaColors.primary,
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

                          // Player Controls
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 36, // w-9
                                height: 36, // h-9
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    _appState.toggleLikeCurrentTrack();
                                  },
                                  icon: Icon(
                                    Icons.favorite_rounded,
                                    size: 20,
                                    color: _appState.isCurrentTrackLiked
                                        ? DundaColors.secondary
                                        : DundaColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4), // gap-space-xs
                              PressableScaleButton(
                                pressedScale: 0.90,
                                onTap: _toggleMiniPlay,
                                child: Container(
                                  width: 40, // w-10
                                  height: 40, // h-10
                                  decoration: BoxDecoration(
                                    color: DundaColors.primaryContainer,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.25),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    _isMiniPlayerPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 22,
                                    color: DundaColors.onPrimaryContainer,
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
        ),
      ),
    );
  }
}

class _ArtistTrackData {
  final String rank;
  final bool isRankPrimary;
  final String title;
  final String streams;
  final bool isStreamsPrimary;
  final String producer;
  final bool isProducerSecondary;
  final bool hasPrimaryTintOverlay;
  final bool hasHqBadge;
  final bool hasDownloadedIcon;
  final String imageUrl;

  const _ArtistTrackData({
    required this.rank,
    required this.isRankPrimary,
    required this.title,
    required this.streams,
    required this.isStreamsPrimary,
    required this.producer,
    required this.isProducerSecondary,
    required this.hasPrimaryTintOverlay,
    required this.hasHqBadge,
    required this.hasDownloadedIcon,
    required this.imageUrl,
  });
}

class _ArtistTrackRowItem extends StatefulWidget {
  final _ArtistTrackData track;
  final VoidCallback onTap;

  const _ArtistTrackRowItem({
    required this.track,
    required this.onTap,
  });

  @override
  State<_ArtistTrackRowItem> createState() => _ArtistTrackRowItemState();
}

class _ArtistTrackRowItemState extends State<_ArtistTrackRowItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.track;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(8), // p-space-sm
          decoration: BoxDecoration(
            color: _isHovered
                ? DundaColors.surfaceContainer
                : DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8), // rounded-lg
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    SizedBox(
                      width: 16, // w-4
                      child: Text(
                        t.rank,
                        textAlign: TextAlign.center,
                        style: DundaTypography.labelMd(
                          color: t.isRankPrimary
                              ? DundaColors.primary
                              : DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12), // gap-space-md
                    Container(
                      width: 48, // w-12
                      height: 48, // h-12
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6), // rounded-md
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            t.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.music_note_rounded,
                              color: DundaColors.primary,
                            ),
                          ),
                          if (t.hasPrimaryTintOverlay)
                            Container(
                              color:
                                  DundaColors.primary.withValues(alpha: 0.10),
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
                            t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.titleSm(
                              color: DundaColors.onSurface,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                t.streams,
                                style: DundaTypography.bodySm(
                                  color: t.isStreamsPrimary
                                      ? DundaColors.primary
                                      : DundaColors.onSurfaceVariant,
                                ).copyWith(
                                  fontWeight: t.isStreamsPrimary
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                              const SizedBox(width: 6), // gap-1.5
                              Text(
                                '•',
                                style: DundaTypography.bodySm(
                                  color: DundaColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  t.producer,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.bodySm(
                                    color: t.isProducerSecondary
                                        ? DundaColors.secondary
                                        : DundaColors.onSurfaceVariant,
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (t.hasHqBadge)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6, // px-1.5
                        vertical: 2, // py-0.5
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'HQ',
                        style: DundaTypography.labelSm(
                          color: DundaColors.primary,
                        ).copyWith(fontSize: 10),
                      ),
                    ),
                  if (t.hasDownloadedIcon)
                    const Icon(
                      Icons.download_done_rounded,
                      size: 16,
                      color: DundaColors.primary,
                    ),
                  const SizedBox(width: 4), // gap-space-xs
                  SizedBox(
                    width: 32, // w-8
                    height: 32, // h-8
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {},
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 18,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscographyTabPill extends StatefulWidget {
  final String label;
  final IconData? leadingIcon;
  final Color? defaultTextColor;

  const _DiscographyTabPill({
    required this.label,
    this.leadingIcon,
    this.defaultTextColor,
  });

  @override
  State<_DiscographyTabPill> createState() => _DiscographyTabPillState();
}

class _DiscographyTabPillState extends State<_DiscographyTabPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final textColor = _isHovered
        ? DundaColors.onSurface
        : (widget.defaultTextColor ?? DundaColors.onSurfaceVariant);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14, // px-3.5
            vertical: 6, // py-1.5
          ),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(
                  widget.leadingIcon,
                  size: 14,
                  color: textColor,
                ),
                const SizedBox(width: 4), // gap-1
              ],
              Text(
                widget.label,
                style: DundaTypography.labelSm(
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProducedBeatData {
  final IconData badgeIcon;
  final String badgeLabel;
  final String title;
  final String artist;
  final String credit;
  final String imageUrl;

  const _ProducedBeatData({
    required this.badgeIcon,
    required this.badgeLabel,
    required this.title,
    required this.artist,
    required this.credit,
    required this.imageUrl,
  });
}

class _ArtistHoverIconButton extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color defaultColor;
  final Color hoverColor;
  final VoidCallback onTap;

  const _ArtistHoverIconButton({
    required this.icon,
    required this.size,
    required this.defaultColor,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  State<_ArtistHoverIconButton> createState() => _ArtistHoverIconButtonState();
}

class _ArtistHoverIconButtonState extends State<_ArtistHoverIconButton> {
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

class _ArtistPulseOverlay extends StatefulWidget {
  final Color color;

  const _ArtistPulseOverlay({required this.color});

  @override
  State<_ArtistPulseOverlay> createState() => _ArtistPulseOverlayState();
}

class _ArtistPulseOverlayState extends State<_ArtistPulseOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
      lowerBound: 0.35,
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
      child: Container(color: widget.color),
    );
  }
}
