import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import '../state/dunda_state_controller.dart';

/// Screen 10: Dunda — Settings, Audio Engine, Storage & Legal Compliance Screen
/// Exact 1:1 conversion of the shared HTML/Tailwind/JS mobile_stack code.
class DundaSettingsScreen extends StatefulWidget {
  const DundaSettingsScreen({super.key});

  @override
  State<DundaSettingsScreen> createState() => _DundaSettingsScreenState();
}

class _DundaSettingsScreenState extends State<DundaSettingsScreen> {
  final DundaStateController _appState = DundaStateController.instance;

  // Interactive Audio Streaming states
  String get _cellularQuality => _appState.cellularStreamingQuality;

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
  bool _extremeLowBandwidth = true;
  bool _minibusBassBoost = true;
  bool _liveFmVolumeMatch = true;
  double _crossfadeSeconds = 4.0;

  // Interactive Storage states
  String _preferredStorageDrive = 'sd'; // 'internal' | 'sd'
  bool _downloadWifiOnly = true;
  bool _smartOvernightCache = true;

  // Interactive Hardware & Minibus Transit states
  bool _fmModulatorAutoBroadcast = true;
  bool _lockScreenDynamicLyrics = true;

  // Interactive Notifications & Alerts states
  bool _djOnAirAlerts = true;
  bool _localReleaseRadar = true;
  bool _momoExpiryHeadsUp = true;

  // Interactive Language & Dialect state
  String _selectedLanguage = 'English (Global)';

  String get _cellularQualityBadgeLabel {
    switch (_cellularQuality) {
      case 'saver':
        return 'Data Saver';
      case 'studio':
        return 'Studio';
      case 'balanced':
      default:
        return 'Balanced';
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: DundaColors.surfaceContainerLowest,
      body: Stack(
        children: [
          // Main Sheet Container (mt-space-2xl bg-surface-container rounded-t-xl)
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topPadding + 64, // pt-16
                bottom: bottomPadding + 112, // pb-28
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12), // rounded-t-xl
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.25),
                      blurRadius: 32,
                      spreadRadius: -4,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16, // px-gutter
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sheet Drag Handle
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 8, // pt-space-sm
                          bottom: 4, // pb-space-xs
                        ),
                        child: Center(
                          child: Container(
                            width: 40, // w-10
                            height: 4, // h-1
                            decoration: BoxDecoration(
                              color: DundaColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 1. Header Context Banner
                      _buildHeaderContextBanner(),
                      const SizedBox(height: 16), // mb-space-lg

                      // 2. Account & Subscription Quick Bar
                      _buildAccountSubscriptionSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 3. Audio Streaming & Download Settings
                      _buildAudioStreamingSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 4. Offline Vault & Storage Management
                      _buildOfflineVaultStorageSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 5. Hardware, Transit & Minibus Mode
                      _buildMinibusTransitHardwareSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 6. Notifications & Broadcast Alerts
                      _buildNotificationsAlertsSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 7. Language & Regional Dialects
                      _buildLanguageDialectsSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 8. Comprehensive Legal & Regulatory Compliance
                      _buildLegalComplianceSection(),
                      const SizedBox(height: 24), // mb-space-xl

                      // 9. App Diagnostics & Support Footer
                      _buildAppDiagnosticsAndFooterSection(),
                    ],
                  ),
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
        ],
      ),
    );
  }

  /// Fixed Top Header (`<header class="fixed top-0 inset-x-0 z-50...">`)
  Widget _buildFixedHeader(double topPadding) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer.withValues(alpha: 0.90),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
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
                  // Close Button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).maybePop();
                    },
                    child: Container(
                      width: 44, // w-11
                      height: 44, // h-11
                      decoration: const BoxDecoration(
                        color: DundaColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),

                  // Center Title
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Settings',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DundaTypography.headlineMd(
                          color: DundaColors.onSurface,
                        ).copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                        ),
                      ),
                    ),
                  ),

                  // Right Profile Icon Circle
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: DundaColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: DundaColors.secondary,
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

  /// Section 1: Header Context Banner
  Widget _buildHeaderContextBanner() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SettingsPulseDot(
              size: 6, // w-1.5 h-1.5
              color: DundaColors.primary,
            ),
            const SizedBox(width: 4), // gap-space-xs
            Text(
              'APP SETTINGS',
              style: DundaTypography.labelMd(
                color: DundaColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4), // mb-1
        Text(
          'Settings & Preferences',
          style: DundaTypography.headlineXl(
            color: DundaColors.onSurface,
          ),
        ),
        const SizedBox(height: 4), // mt-1
        Text(
          'Manage sound quality, saved songs, passes, and app rules',
          style: DundaTypography.bodyMd(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Section 2: Account & Subscription Quick Bar
  Widget _buildAccountSubscriptionSection() {
    return Container(
      decoration: BoxDecoration(
        color: DundaColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12), // rounded-xl
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Ambient Glow (-right-10 -bottom-10 w-36 h-36 bg-primary/10 blur-2xl)
          Positioned(
            right: -40,
            bottom: -40,
            child: IgnorePointer(
              child: AmbientGlowOrb(
                width: 144,
                height: 144,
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
                // Top Row: Avatar CM + Name + MTN MoMo Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                        SizedBox(
                          width: 48, // w-12
                          height: 48, // h-12
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: const BoxDecoration(
                                  color: DundaColors.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'CM',
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.secondary,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Positioned(
                                bottom: -4,
                                right: -4,
                                child: Container(
                                  width: 16, // w-4
                                  height: 16, // h-4
                                  decoration: const BoxDecoration(
                                    color: DundaColors.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 10,
                                    color: DundaColors.onPrimary,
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
                                'Chileshe Mwewa',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ),
                              ),
                              Text(
                                '@chileshe_beats',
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, // px-2.5
                        vertical: 4, // py-1
                      ),
                      decoration: BoxDecoration(
                        color: DundaColors.secondaryContainer
                            .withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6, // w-1.5
                            height: 6, // h-1.5
                            decoration: const BoxDecoration(
                              color: DundaColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4), // gap-1
                          Text(
                            'MTN MoMo',
                            style: DundaTypography.labelSm(
                              color: DundaColors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12), // mb-space-md

                // Plan Status Badge
                Container(
                  padding: const EdgeInsets.all(12), // p-space-md
                  decoration: BoxDecoration(
                    color: DundaColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8), // rounded-lg
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 32, // w-8
                              height: 32, // h-8
                              decoration: BoxDecoration(
                                color:
                                    DundaColors.primary.withValues(alpha: 0.10),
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
                                    '7-Day Commuter Pass',
                                    style: DundaTypography.labelMd(
                                      color: DundaColors.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Renews Friday, 23:59 • K15.00 via MoMo',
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
                          horizontal: 8, // px-2
                          vertical: 2, // py-0.5
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'ACTIVE',
                          style: DundaTypography.labelSm(
                            color: DundaColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12), // mb-space-md

                // Manage Subscription & Billing Button
                PressableScaleButton(
                  pressedScale: 0.98,
                  onTap: () {
                    Navigator.of(context).pushNamed('/profile');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10, // py-2.5
                      horizontal: 12, // px-space-md
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.credit_card_rounded,
                          size: 18,
                          color: DundaColors.primary,
                        ),
                        const SizedBox(width: 8), // gap-space-sm
                        Flexible(
                          child: Text(
                            'Manage Subscription & Billing',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontSize: 14),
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

  /// Section 3: Audio Streaming & Download Settings
  Widget _buildAudioStreamingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.equalizer_rounded,
          title: 'Audio Quality & Streaming',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cellular Streaming Quality
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mobile Data Sound Quality',
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontSize: 16),
                        ),
                        Text(
                          'Adjusts sound to save data when moving',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, // px-2
                      vertical: 2, // py-0.5
                    ),
                    decoration: BoxDecoration(
                      color: DundaColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _cellularQualityBadgeLabel,
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12), // space-y-space-sm + pt-1
              Row(
                children: [
                  Expanded(
                    child: _buildCellularQualityOption(
                      id: 'saver',
                      eyebrow: 'DATA SAVER',
                      bitrate: 'Uses Less Data',
                    ),
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Expanded(
                    child: _buildCellularQualityOption(
                      id: 'balanced',
                      eyebrow: 'BALANCED',
                      bitrate: 'Good Sound',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _buildCellularQualityOption(
                      id: 'studio',
                      eyebrow: 'STUDIO',
                      bitrate: 'Best Sound',
                    ),
                  ),
                ],
              ),
              _buildDivider(),

              // Wi-Fi Streaming Quality
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wi-Fi Sound Quality',
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onSurface,
                          ).copyWith(fontSize: 16),
                        ),
                        Text(
                          'Clear, full sound on Wi-Fi',
                          style: DundaTypography.bodySm(
                            color: DundaColors.onSurfaceVariant,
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
                      color: DundaColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Studio Master FLAC',
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              _buildDivider(),

              // Extreme Low-Bandwidth Mode
              _buildSettingSwitchRow(
                title: 'Weak Network Mode',
                badgeText: 'MINIBUS READY',
                badgeBg: DundaColors.secondary.withValues(alpha: 0.10),
                badgeFg: DundaColors.secondary,
                subtitle:
                    'Keeps music playing smoothly when the network is busy',
                value: _extremeLowBandwidth,
                onChanged: () {
                  setState(() {
                    _extremeLowBandwidth = !_extremeLowBandwidth;
                  });
                },
              ),
              _buildDivider(),

              // Equalizer & Bass Boost
              _buildSettingSwitchRow(
                title: 'Bus & Speaker Bass Boost',
                subtitle:
                    'Makes music clearer in cars, buses, and noisy places',
                value: _minibusBassBoost,
                onChanged: () {
                  setState(() {
                    _minibusBassBoost = !_minibusBassBoost;
                  });
                },
              ),
              _buildDivider(),

              // Audio Normalization
              _buildSettingSwitchRow(
                title: 'Keep Volume Even',
                subtitle:
                    'Stops sudden loud jumps between radio and songs',
                value: _liveFmVolumeMatch,
                onChanged: () {
                  setState(() {
                    _liveFmVolumeMatch = !_liveFmVolumeMatch;
                  });
                },
              ),
              _buildDivider(),

              // Gapless Crossfade Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Smooth Song Mixing',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_crossfadeSeconds.round()} seconds',
                    style: DundaTypography.labelMd(
                      color: DundaColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4), // space-y-space-xs
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 6, // h-1.5
                  activeTrackColor: DundaColors.primaryContainer,
                  inactiveTrackColor: DundaColors.surfaceContainer,
                  thumbColor: DundaColors.primaryContainer,
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: _crossfadeSeconds,
                  min: 0,
                  max: 12,
                  divisions: 12,
                  onChanged: (val) {
                    setState(() {
                      _crossfadeSeconds = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Off (0s)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'Club Blend (6s)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.labelSm(
                        color: DundaColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'Maximum (12s)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
      ],
    );
  }

  Widget _buildCellularQualityOption({
    required String id,
    required String eyebrow,
    required String bitrate,
  }) {
    final isSelected = _cellularQuality == id;
    return GestureDetector(
      onTap: () {
        _appState.setCellularStreamingQuality(id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(8), // p-2
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.primary.withValues(alpha: 0.15)
              : DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(8), // rounded-lg
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E676).withValues(alpha: 0.15),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: DundaTypography.labelSm(
                color: isSelected
                    ? DundaColors.primary
                    : DundaColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            Text(
              bitrate,
              style: DundaTypography.headlineMd(
                color: isSelected ? DundaColors.primary : DundaColors.onSurface,
              ).copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section 4: Offline Vault & Storage Management
  Widget _buildOfflineVaultStorageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.sd_card_outlined,
          title: 'Saved Music & Storage',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Visual Storage Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'App Storage: 2.4 GB',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DundaTypography.bodyMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '14.6 GB Available',
                    style: DundaTypography.bodySm(
                      color: DundaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6), // mb-1.5
              Container(
                height: 12, // h-3
                padding: const EdgeInsets.all(2), // p-0.5
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 28, // 28%
                      child: Container(
                        decoration: const BoxDecoration(
                          color: DundaColors.primary,
                          borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(9999),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 38, // 38%
                      child: Container(
                        color: DundaColors.secondaryContainer,
                      ),
                    ),
                    Expanded(
                      flex: 34, // flex-1
                      child: Container(
                        decoration: const BoxDecoration(
                          color: DundaColors.surfaceVariant,
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(9999),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // mt-2
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildStorageLegendDot(
                    color: DundaColors.primary,
                    label: 'Phone (1.0 GB)',
                  ),
                  _buildStorageLegendDot(
                    color: DundaColors.secondaryContainer,
                    label: 'SD Card (1.4 GB)',
                  ),
                  _buildStorageLegendDot(
                    color: DundaColors.surfaceVariant,
                    label: 'Free Space',
                  ),
                ],
              ),
              _buildDivider(),

              // Preferred Storage Drive
              Text(
                'Preferred Storage Drive',
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(fontSize: 16),
              ),
              const SizedBox(height: 8), // mb-space-sm
              Row(
                children: [
                  Expanded(
                    child: _buildStorageDriveButton(
                      id: 'internal',
                      icon: Icons.phone_android_rounded,
                      title: 'Internal',
                      subtitle: '64 GB Total',
                    ),
                  ),
                  const SizedBox(width: 8), // gap-space-sm
                  Expanded(
                    child: _buildStorageDriveButton(
                      id: 'sd',
                      icon: Icons.sd_storage_outlined,
                      title: 'SanDisk 32GB',
                      subtitle: 'Micro-SD Card',
                    ),
                  ),
                ],
              ),
              _buildDivider(),

              // Download over Wi-Fi Only
              _buildSettingSwitchRow(
                title: 'Download on Wi-Fi Only',
                subtitle: 'Saves your mobile data',
                value: _downloadWifiOnly,
                onChanged: () {
                  setState(() {
                    _downloadWifiOnly = !_downloadWifiOnly;
                  });
                },
              ),
              _buildDivider(),

              // Smart Overnight Auto-Cache
              _buildSettingSwitchRow(
                title: 'Save New Hits Overnight',
                subtitle:
                    'Saves morning radio highlights and Top 10 songs overnight on Wi-Fi',
                value: _smartOvernightCache,
                onChanged: () {
                  setState(() {
                    _smartOvernightCache = !_smartOvernightCache;
                  });
                },
              ),
              _buildDivider(),

              // Storage Actions
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10, // py-2.5
                          horizontal: 8, // px-space-sm
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cleaning_services_outlined,
                              size: 16,
                              color: DundaColors.secondary,
                            ),
                            const SizedBox(width: 6), // gap-1.5
                            Flexible(
                              child: Text(
                                'Clear Temp Files (840 MB)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.onSurface,
                                ).copyWith(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // gap-space-sm
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10, // py-2.5
                          horizontal: 8, // px-space-sm
                        ),
                        decoration: BoxDecoration(
                          color: DundaColors.errorContainer
                              .withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(8), // rounded-lg
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.delete_sweep_outlined,
                              size: 16,
                              color: DundaColors.error,
                            ),
                            const SizedBox(width: 6), // gap-1.5
                            Flexible(
                              child: Text(
                                'Delete Downloads',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DundaTypography.headlineMd(
                                  color: DundaColors.error,
                                ).copyWith(fontSize: 12),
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
        ),
      ],
    );
  }

  Widget _buildStorageLegendDot({
    required Color color,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10, // w-2.5
          height: 10, // h-2.5
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6), // gap-1.5
        Text(
          label,
          style: DundaTypography.labelSm(
            color: DundaColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStorageDriveButton({
    required String id,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _preferredStorageDrive == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _preferredStorageDrive = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12), // p-3
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.primary.withValues(alpha: 0.10)
              : DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(8), // rounded-lg
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E676).withValues(alpha: 0.10),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected
                        ? DundaColors.primary
                        : DundaColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8), // gap-space-sm
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: isSelected
                                ? DundaColors.primary
                                : DundaColors.onSurface,
                          ).copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.labelSm(
                            color: isSelected
                                ? DundaColors.primary.withValues(alpha: 0.80)
                                : DundaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: DundaColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  /// Section 5: Hardware, Transit & Minibus Mode
  Widget _buildMinibusTransitHardwareSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.directions_bus_outlined,
          title: 'Car, Bus & Data Saver',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Minibus FM Modulator Auto-Pairing (amber switch when active!)
              _buildSettingSwitchRow(
                title: 'Car & Bus Radio Connect',
                badgeText: 'FM',
                badgeBg:
                    DundaColors.secondaryContainer.withValues(alpha: 0.20),
                badgeFg: DundaColors.secondary,
                subtitle:
                    'Plays Dunda through a car or bus radio on 88.5 FM or 104.1 FM',
                value: _fmModulatorAutoBroadcast,
                activeTrackColor: DundaColors.secondaryContainer,
                onChanged: () {
                  setState(() {
                    _fmModulatorAutoBroadcast = !_fmModulatorAutoBroadcast;
                  });
                },
              ),
              _buildDivider(),

              // Zero-Rated Carrier Status
              Container(
                padding: const EdgeInsets.all(12), // p-space-md
                decoration: BoxDecoration(
                  color: DundaColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8), // rounded-lg
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 32, // w-8
                            height: 32, // h-8
                            decoration: BoxDecoration(
                              color:
                                  DundaColors.primary.withValues(alpha: 0.20),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.cell_tower_rounded,
                              size: 18,
                              color: DundaColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8), // gap-space-sm
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Free Data Streaming',
                                  style: DundaTypography.headlineMd(
                                    color: DundaColors.onSurface,
                                  ).copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Active on mobile data bundles',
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
                    Text(
                      'DATA-FREE',
                      style: DundaTypography.labelSm(
                        color: DundaColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDivider(),

              // Lock Screen Widget
              _buildSettingSwitchRow(
                title: 'Lock Screen Lyrics & Radio',
                subtitle:
                    'Shows live radio station and lyrics on your lock screen',
                value: _lockScreenDynamicLyrics,
                onChanged: () {
                  setState(() {
                    _lockScreenDynamicLyrics = !_lockScreenDynamicLyrics;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section 6: Notifications & Broadcast Alerts
  Widget _buildNotificationsAlertsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.notifications_active_outlined,
          title: 'Notifications & Alerts',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSettingSwitchRow(
                title: 'Studio DJ "ON AIR" Alerts',
                subtitle:
                    'Alerts you when favorite radio hosts go live',
                value: _djOnAirAlerts,
                onChanged: () {
                  setState(() {
                    _djOnAirAlerts = !_djOnAirAlerts;
                  });
                },
              ),
              _buildDivider(),
              _buildSettingSwitchRow(
                title: 'New Song Alerts',
                subtitle:
                    'Exclusive drops from top artists & Global Top 50',
                value: _localReleaseRadar,
                onChanged: () {
                  setState(() {
                    _localReleaseRadar = !_localReleaseRadar;
                  });
                },
              ),
              _buildDivider(),
              _buildSettingSwitchRow(
                title: 'Pass Renewal Reminder',
                subtitle:
                    'Reminds you 6 hours before your pass ends',
                value: _momoExpiryHeadsUp,
                onChanged: () {
                  setState(() {
                    _momoExpiryHeadsUp = !_momoExpiryHeadsUp;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section 7: Language & Regional Dialects
  Widget _buildLanguageDialectsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.translate_rounded,
          title: 'Language & Dialects',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Choose your app language and radio greetings:',
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12), // mb-space-md
              Row(
                children: [
                  Expanded(
                    child: _buildDialectButton(label: 'English (Global)'),
                  ),
                  const SizedBox(width: 4), // gap-space-xs
                  Expanded(
                    child: _buildDialectButton(label: 'Cibemba'),
                  ),
                ],
              ),
              const SizedBox(height: 4), // gap-space-xs
              Row(
                children: [
                  Expanded(
                    child: _buildDialectButton(label: 'Chinyanja'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _buildDialectButton(label: 'Chitonga'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _buildDialectButton(
                label: 'Silozi',
                trailingNote: 'Regional Language',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDialectButton({
    required String label,
    String? trailingNote,
  }) {
    final isSelected = _selectedLanguage == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguage = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12), // p-3
        decoration: BoxDecoration(
          color: isSelected
              ? DundaColors.primary.withValues(alpha: 0.15)
              : DundaColors.surfaceContainer,
          borderRadius: BorderRadius.circular(8), // rounded-lg
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.headlineMd(
                  color:
                      isSelected ? DundaColors.primary : DundaColors.onSurface,
                ).copyWith(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                size: 18,
                color: DundaColors.primary,
              )
            else if (trailingNote != null)
              Flexible(
                child: Text(
                  trailingNote,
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
    );
  }

  /// Section 8: Comprehensive Legal & Regulatory Compliance
  Widget _buildLegalComplianceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitleRow(
          icon: Icons.policy_outlined,
          title: 'Rules & Legal Info',
        ),
        const SizedBox(height: 12), // mb-space-md
        Container(
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const _LegalComplianceRow(
                title: 'Terms of Service',
                subtitle:
                    'Updated March 2025 • Rules for using Dunda',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              _LegalComplianceRow(
                title: 'Privacy Policy & Data Protection',
                badgeText: 'ACT NO. 3',
                badgeBg: DundaColors.primary.withValues(alpha: 0.10),
                badgeFg: DundaColors.primary,
                subtitle:
                    'How we keep your info safe',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              _LegalComplianceRow(
                title: 'Music Rights & Artist Pay',
                badgeText: 'ZAMCOPS',
                badgeBg: DundaColors.secondary.withValues(alpha: 0.10),
                badgeFg: DundaColors.secondary,
                subtitle:
                    'Licensed globally so artists get paid fairly',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              const _LegalComplianceRow(
                title: 'Mobile Money & Refunds',
                subtitle:
                    'How MTN MoMo, Airtel Money & Zamtel payments work',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              const _LegalComplianceRow(
                title: 'Radio Station Rules',
                subtitle:
                    'Licensed live radio stations',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              const _LegalComplianceRow(
                title: 'App Info & Licenses',
                subtitle:
                    'Software notices for the Dunda app',
              ),
              Container(
                height: 1,
                color: DundaColors.surfaceContainerHighest,
              ),
              const _LegalComplianceRow(
                title: 'Report Copied Music',
                leadingIcon: Icons.verified_user_outlined,
                leadingIconColor: DundaColors.secondary,
                backgroundColor: DundaColors.surfaceContainer,
                subtitle:
                    'Tell our team about copied songs or missing artist credit',
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section 9: App Diagnostics & Support Footer
  Widget _buildAppDiagnosticsAndFooterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Diagnostics Box
        Container(
          padding: const EdgeInsets.all(16), // p-space-lg
          decoration: BoxDecoration(
            color: DundaColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          child: Column(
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
                  Icons.radio_outlined,
                  size: 22,
                  color: DundaColors.primary,
                ),
              ),
              const SizedBox(height: 8), // mb-2
              Text(
                'Dunda Music & Radio',
                textAlign: TextAlign.center,
                style: DundaTypography.headlineMd(
                  color: DundaColors.onSurface,
                ).copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Version 2.4.1',
                textAlign: TextAlign.center,
                style: DundaTypography.bodySm(
                  color: DundaColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Made for Music Lovers',
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: DundaColors.onSurfaceVariant.withValues(alpha: 0.80),
                ),
              ),
              const SizedBox(height: 12), // pt-2
              PressableScaleButton(
                pressedScale: 0.98,
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12, // py-3
                    horizontal: 12, // px-space-md
                  ),
                  decoration: BoxDecoration(
                    color: DundaColors.primary,
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 20,
                        color: DundaColors.onPrimary,
                      ),
                      const SizedBox(width: 8), // gap-space-sm
                      Flexible(
                        child: Text(
                          'WhatsApp Support (+260 96 000 DUNDA)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DundaTypography.headlineMd(
                            color: DundaColors.onPrimary,
                          ).copyWith(
                            fontSize: 14,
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
        const SizedBox(height: 20), // space-y-space-md + pt-space-sm

        // Sign Out & Danger Actions
        GestureDetector(
          onTap: () {
            Navigator.of(context)
                .pushNamedAndRemoveUntil('/login', (route) => false);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12), // py-3
            decoration: BoxDecoration(
              color: DundaColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(9999),
            ),
            alignment: Alignment.center,
            child: Text(
              'Sign Out of @chileshe_beats',
              style: DundaTypography.headlineMd(
                color: DundaColors.onSurface,
              ).copyWith(fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 4), // space-y-space-xs
        GestureDetector(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8), // py-2
            child: Text(
              'Delete Account & Saved Songs',
              textAlign: TextAlign.center,
              style: DundaTypography.headlineMd(
                color: DundaColors.error,
              ).copyWith(fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitleRow({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: DundaColors.primary,
        ),
        const SizedBox(width: 4), // gap-space-xs
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DundaTypography.headlineLg(
              color: DundaColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16), // space-y-space-lg
      child: Container(
        height: 1,
        color: DundaColors.surfaceContainerHighest,
      ),
    );
  }

  Widget _buildSettingSwitchRow({
    required String title,
    String? badgeText,
    Color? badgeBg,
    Color? badgeFg,
    required String subtitle,
    required bool value,
    Color activeTrackColor = DundaColors.primaryContainer,
    required VoidCallback onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 12), // pr-space-md
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 4, // gap-space-xs
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: DundaTypography.headlineMd(
                        color: DundaColors.onSurface,
                      ).copyWith(fontSize: 16),
                    ),
                    if (badgeText != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6, // px-1.5
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeText,
                          style: DundaTypography.labelSm(
                            color: badgeFg,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 10),
                        ),
                      ),
                  ],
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
            width: 44, // w-11
            height: 24, // h-6
            padding: const EdgeInsets.all(2), // top-[2px] left-[2px]
            decoration: BoxDecoration(
              color: value
                  ? activeTrackColor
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
                decoration: const BoxDecoration(
                  color: DundaColors.onSurface,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegalComplianceRow extends StatefulWidget {
  final String title;
  final String? badgeText;
  final Color? badgeBg;
  final Color? badgeFg;
  final IconData? leadingIcon;
  final Color? leadingIconColor;
  final Color? backgroundColor;
  final String subtitle;

  const _LegalComplianceRow({
    required this.title,
    this.badgeText,
    this.badgeBg,
    this.badgeFg,
    this.leadingIcon,
    this.leadingIconColor,
    this.backgroundColor,
    required this.subtitle,
  });

  @override
  State<_LegalComplianceRow> createState() => _LegalComplianceRowState();
}

class _LegalComplianceRowState extends State<_LegalComplianceRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed('/privacy-policy');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16), // p-space-lg
          color: _isHovered
              ? DundaColors.surfaceBright
              : (widget.backgroundColor ?? DundaColors.surfaceContainerHigh),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12), // pr-space-md
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 4, // gap-space-xs
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (widget.leadingIcon != null)
                            Icon(
                              widget.leadingIcon,
                              size: 18,
                              color: widget.leadingIconColor ??
                                  DundaColors.secondary,
                            ),
                          Text(
                            widget.title,
                            style: DundaTypography.headlineMd(
                              color: DundaColors.onSurface,
                            ).copyWith(fontSize: 16),
                          ),
                          if (widget.badgeText != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6, // px-1.5
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: widget.badgeBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                widget.badgeText!,
                                style: DundaTypography.labelSm(
                                  color: widget.badgeFg,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2), // mt-0.5
                      Text(
                        widget.subtitle,
                        style: DundaTypography.bodySm(
                          color: DundaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: DundaColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsPulseDot extends StatefulWidget {
  final double size;
  final Color color;

  const _SettingsPulseDot({
    required this.size,
    required this.color,
  });

  @override
  State<_SettingsPulseDot> createState() => _SettingsPulseDotState();
}

class _SettingsPulseDotState extends State<_SettingsPulseDot>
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
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
