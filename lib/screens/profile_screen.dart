import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';
import '../widgets/dunda_motion.dart';

class DundaProfileScreen extends StatefulWidget {
  const DundaProfileScreen({super.key});

  @override
  State<DundaProfileScreen> createState() => _DundaProfileScreenState();
}

class _DundaProfileScreenState extends State<DundaProfileScreen> {
  final DundaStateController _appState = DundaStateController.instance;
  bool _dataSaverEnabled = true;
  bool _isMiniFavorited = false;

  static const String _dundaLogoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDLff_A9eCZrCVifmM0GmNZ-VIIYY6p5EMnL-D4CvmskUf1c2HW_GCgUrTKFKI0PZS3Cjki_Sk3kLSvxHYSazhF7u6MpepGGYTcaHZvQ6yszGaS-JMlJrVUQmx3dVVWIUegmwMATSJ1XWdk7GffZd7qf4UrGQ-OiDdzFMbQZRdvZEpfrKVQUQJe8SeycE3ZHCRPZIiHJgSktzrwkWg8MvocC-uWKw7mk_Gym08chUbe';

  static const String _avatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDnBD6U2uTso7WUb9yQj9yWAHYJ2UvsRwWECzwoxzkaLEHi4oohQn5zlr8KoXm8w-NgJOnAFJl_yS5uLR4LdDjhcjK6hEa-ml9J2fCvZXvK6a03Qm34U8gBkgLU1aLpOJ_waN8R_eMBgo-zEyKo5GIKJtHo5qQfX3KMwWjTLJf-oeTi2p0Nhp59PST8mjxKcPA-r0Thwk0MUYlCb0WwcmWI5P6__oNRwmNCYkxXpDE';

  void _showSnack(String message) {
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
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surface,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              top: topPadding + 76,
              bottom: bottomPadding + 156,
              left: 16,
              right: 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DundaStaggeredEntrance(
                      delay: const Duration(milliseconds: 40),
                      child: _buildIdentityCard(),
                    ),
                    const SizedBox(height: 20),
                    DundaStaggeredEntrance(
                      delay: const Duration(milliseconds: 100),
                      child: _buildActivePassCard(),
                    ),
                    const SizedBox(height: 12),
                    DundaStaggeredEntrance(
                      delay: const Duration(milliseconds: 140),
                      child: _buildPassesTeaserRow(),
                    ),
                    const SizedBox(height: 24),
                    DundaStaggeredEntrance(
                      delay: const Duration(milliseconds: 180),
                      child: _buildPreferencesSection(),
                    ),
                    const SizedBox(height: 24),
                    DundaStaggeredEntrance(
                      delay: const Duration(milliseconds: 220),
                      child: _buildSupportAndLogoutSection(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFixedTopHeader(topPadding),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomPadding + 72,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _buildFloatingMiniPlayer(),
              ),
            ),
          ),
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

  Widget _buildFixedTopHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLowest.withValues(alpha: 0.85),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 8,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Text(
                      'Profile',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PressableScaleButton(
                            pressedScale: 0.94,
                            onTap: () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                Navigator.of(context)
                                    .pushReplacementNamed('/home');
                              }
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: DundaColors.onSurface,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            height: 28,
                            width: 28,
                            child: Image.network(
                              _dundaLogoUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.graphic_eq_rounded,
                                color: DundaColors.secondary,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      PressableScaleButton(
                        pressedScale: 0.94,
                        onTap: () =>
                            Navigator.of(context).pushNamed('/settings'),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: DundaColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.settings_outlined,
                            color: DundaColors.secondary,
                            size: 20,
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

  Widget _buildIdentityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: DundaElevation.emeraldGlow(alpha: 0.25, blur: 16),
                ),
                clipBehavior: Clip.antiAlias,
                child: const DundaNetworkImage(
                  url: _avatarUrl,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: -3,
                right: -3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.primary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'VIP',
                    style: DundaTypography.labelSm(
                      color: DundaColors.onPrimary,
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: 9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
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
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: DundaColors.primaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '@chileshe_beats',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DundaTypography.bodySm(
                    color: DundaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PingDot(
                        size: 6,
                        color: DundaColors.primaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Active VIP Listener',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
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

  Widget _buildActivePassCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        boxShadow: DundaElevation.cardLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: DundaColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: DundaColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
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
                        Text(
                          '• 3 days remaining',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '7-Day Unlimited Commuter',
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Zero-data offline vault & FM priority queue',
                      style: DundaTypography.bodySm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: DundaColors.primaryContainer.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.electric_bolt_rounded,
                  color: DundaColors.primaryContainer,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PressableScaleButton(
                  pressedScale: 0.96,
                  onTap: () => _showSnack('Plan renewal checkout opened'),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: DundaColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: DundaElevation.emeraldGlow(
                        alpha: 0.25,
                        blur: 12,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.autorenew_rounded,
                          size: 18,
                          color: DundaColors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Extend Plan',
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
              const SizedBox(width: 8),
              PressableScaleButton(
                pressedScale: 0.96,
                onTap: () => Navigator.of(context).pushNamed('/settings'),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.settings_suggest_rounded,
                        size: 18,
                        color: DundaColors.onSurface,
                      ),
                      const SizedBox(width: 6),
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassesTeaserRow() {
    return PressableScaleButton(
      pressedScale: 0.98,
      onTap: () => _showSnack('24h & 30-Day VIP Passes available'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DundaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                color: DundaColors.primaryContainer,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore Passes & Add-ons',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '24h party pass, 30-day VIP & mobile bundles',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: DundaColors.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Preferences & Account',
            style: DundaTypography.headlineMd(
              color: DundaColors.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.offline_bolt_rounded,
                        color: DundaColors.primaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Data Saver Mode',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodyMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Stream at 48kbps on mobile networks',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _dataSaverEnabled,
                      onChanged: (val) =>
                          setState(() => _dataSaverEnabled = val),
                      activeThumbColor: DundaColors.onPrimaryContainer,
                      activeTrackColor: DundaColors.primaryContainer,
                    ),
                  ],
                ),
              ),
              _buildPreferenceRow(
                icon: Icons.equalizer_rounded,
                title: 'Audio Quality',
                subtitle: 'Hi-Fi Master (Opus / FLAC Auto)',
                onTap: () => Navigator.of(context).pushNamed('/settings'),
              ),
              _buildPreferenceRow(
                icon: Icons.sd_card_outlined,
                title: 'Storage & SD Stash',
                subtitle: '1.4 GB used of 8.0 GB SD Card',
                onTap: () =>
                    Navigator.of(context).pushReplacementNamed('/library'),
              ),
              _buildPreferenceRow(
                icon: Icons.translate_rounded,
                title: 'Radio & Audio Prompts',
                subtitle: 'English (Global) & Regional Audio',
                onTap: () => Navigator.of(context).pushNamed('/settings'),
              ),
              _buildPreferenceRow(
                icon: Icons.security_rounded,
                title: 'Account & Security',
                subtitle: 'Mobile Money & Card Linked',
                onTap: () =>
                    Navigator.of(context).pushNamed('/privacy-policy'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferenceRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: DundaColors.onSurfaceVariant,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodyMd(
                      color: DundaColors.onSurface,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: DundaColors.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportAndLogoutSection() {
    return Column(
      children: [
        PressableScaleButton(
          pressedScale: 0.98,
          onTap: () => _showSnack('Opening WhatsApp Help Concierge'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: DundaColors.primaryContainer.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: DundaColors.primaryContainer,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WhatsApp Help Concierge',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodyMd(
                          color: DundaColors.onSurface,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '24/7 Instant Support',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.bodySm(
                          color: DundaColors.primaryContainer,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.open_in_new_rounded,
                  color: DundaColors.primaryContainer,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        PressableScaleButton(
          pressedScale: 0.95,
          onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainer,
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
                const SizedBox(width: 8),
                Text(
                  'Log Out',
                  style: DundaTypography.labelMd(
                    color: DundaColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Dunda Audio Engine v2.4.1',
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingMiniPlayer() {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final track = _appState.currentTrack;
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: DundaColors.surfaceContainerHigh.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(14),
                boxShadow: DundaElevation.cardHigh,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/player'),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: DundaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.album_rounded,
                        color: DundaColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pushNamed('/player'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${track.artist} - ${track.title}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DundaTypography.labelMd(
                                    color: DundaColors.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: DundaColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'HQ',
                                  style: DundaTypography.labelSm(
                                    color: DundaColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Afro-Pop • Live Radio FM',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.bodySm(
                              color: DundaColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _isMiniFavorited = !_isMiniFavorited);
                    },
                    icon: Icon(
                      _isMiniFavorited
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isMiniFavorited
                          ? DundaColors.secondary
                          : DundaColors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  PressableScaleButton(
                    pressedScale: 0.92,
                    onTap: _appState.togglePlayPause,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: DundaColors.primaryContainer,
                        shape: BoxShape.circle,
                        boxShadow: DundaElevation.emeraldGlow(
                          alpha: 0.35,
                          blur: 14,
                        ),
                      ),
                      child: Icon(
                        _appState.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: DundaColors.onPrimaryContainer,
                        size: 24,
                      ),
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
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavTab(
                    icon: Icons.radio_outlined,
                    label: 'Home',
                    onTap: () =>
                        Navigator.of(context).pushReplacementNamed('/home'),
                  ),
                  _buildNavTab(
                    icon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    onTap: () =>
                        Navigator.of(context).pushReplacementNamed('/explore'),
                  ),
                  _buildNavTab(
                    icon: Icons.waves_rounded,
                    label: 'Library',
                    onTap: () =>
                        Navigator.of(context).pushReplacementNamed('/library'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: DundaColors.onSurfaceVariant),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DundaTypography.labelSm(
                color: DundaColors.onSurfaceVariant,
              ).copyWith(letterSpacing: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}
